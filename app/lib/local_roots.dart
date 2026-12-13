// Dossiers LIÉS: les fichiers de l'utilisateur, lus là où ils sont.
//
// Une racine est un dossier que l'app a le droit de lire — rien n'y est
// copié, rien n'y est écrit. Décisions:
//   * PARCOURU, pas indexé: aucune ligne `tracks` avant qu'un fichier ne
//     joue; ce qui est en base reste l'historique, les ♥ et les playlists;
//   * mais CHERCHABLE: une table des NOMS (`linked_entries`, chemin + nom +
//     taille + mtime, rien d'autre) est construite en arrière-plan quand la
//     racine est liée, et c'est elle que l'écran et la recherche lisent;
//   * l'IDENTITÉ d'un fichier lié est `(racine, chemin relatif)`, et c'est le
//     relatif seul qui alimente `ext_key` (LocalDb._relPathOf): le même
//     dossier Dropbox lié sur deux appareils donne les mêmes ♥.
//
// Phase 1 (2026-10-27): bureau seulement. Linux et Windows lisent le chemin
// tel quel; macOS (bac à sable) conserve un SIGNET à portée de sécurité et le
// rouvre au lancement (`rewamp/bookmarks`, AppDelegate.swift) — sans quoi
// l'accès est perdu au redémarrage. iOS (signet de Fichiers) et Android
// (arbre SAF + mise en scène) sont les phases suivantes: le modèle les
// accueille par `kind`, rien d'autre ne les connaît.
import 'dart:async' show Timer, unawaited;
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'engines.dart' show kEngines;
import 'l10n/app_localizations.dart'
    show AppLocalizations, lookupAppLocalizations;
import 'locale_resolution.dart' show resolveAppLocale;
import 'formats.dart' show kCompanionOnlyExts;
import 'local_db.dart';
import 'local_ops.dart';
import 'portable_path.dart';
import 'rewamp_db.dart' show RewampDb;
import 'storage_roots.dart' show rewriteQueueFilePaths;

enum LocalRootKind {
  /// Un chemin natif lu tel quel (Linux, Windows).
  folder,

  /// Un chemin + un signet à portée de sécurité (macOS; iOS plus tard).
  bookmark,

  /// Un arbre SAF (Android) — pas encore.
  saf,
}

class LocalRoot {
  final String id;
  final LocalRootKind kind;
  final String label;

  /// Chemin natif absolu — pour un signet, celui résolu au DERNIER lancement.
  final String path;

  /// Signet (base64), `bookmark` seulement.
  final String? bookmark;
  final DateTime addedAt;

  /// Joignable MAINTENANT (dossier présent, signet résolu). Pas persisté.
  final bool available;

  /// Le dernier parcours a échoué: son message, pour l'écran. Pas persisté.
  final String? scanError;

  const LocalRoot({
    required this.id,
    required this.kind,
    required this.label,
    required this.path,
    this.bookmark,
    required this.addedAt,
    this.available = true,
    this.scanError,
  });

  LocalRoot copyWith({String? label, String? path, bool? available,
      String? bookmark, String? scanError, bool clearScanError = false}) =>
      LocalRoot(
        id: id,
        kind: kind,
        label: label ?? this.label,
        path: path ?? this.path,
        bookmark: bookmark ?? this.bookmark,
        addedAt: addedAt,
        available: available ?? this.available,
        scanError: clearScanError ? null : (scanError ?? this.scanError),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'label': label,
        'path': path,
        if (bookmark != null) 'bookmark': bookmark,
        'addedAt': addedAt.millisecondsSinceEpoch,
      };

  static LocalRoot? fromJson(Map<String, dynamic> j) {
    final id = j['id'];
    final path = j['path'];
    if (id is! String || path is! String || id.isEmpty || path.isEmpty) {
      return null;
    }
    return LocalRoot(
      id: id,
      kind: LocalRootKind.values.firstWhere((k) => k.name == j['kind'],
          orElse: () => LocalRootKind.folder),
      label: (j['label'] as String?) ?? p.basename(path),
      path: path,
      bookmark: j['bookmark'] as String?,
      addedAt: DateTime.fromMillisecondsSinceEpoch(
          (j['addedAt'] as num?)?.toInt() ?? 0),
    );
  }
}

/// Un RACCOURCI vers un sous-dossier d'une racine liée: il s'affiche à côté
/// des racines, mais n'en est pas une — ni parcours, ni table des noms, ni
/// identité. Les fichiers qu'il montre restent ceux de SA racine, relatifs à
/// elle: lier `Downloads` puis `Downloads/rips` ne donne pas deux identités
/// au même fichier (deux ♥, deux résultats de recherche).
class LocalShortcut {
  final String rootId;
  /// Relatif PORTABLE du dossier dans la racine, terminé par '/'.
  final String relDir;
  final String label;
  const LocalShortcut(
      {required this.rootId, required this.relDir, required this.label});

  Map<String, dynamic> toJson() =>
      {'root': rootId, 'rel': relDir, 'label': label};

  static LocalShortcut? fromJson(Map<String, dynamic> j) {
    final root = j['root'], rel = j['rel'], label = j['label'];
    if (root is! String || rel is! String || rel.isEmpty) return null;
    return LocalShortcut(
        rootId: root,
        relDir: rel.endsWith('/') ? rel : '$rel/',
        label: label is String && label.isNotEmpty
            ? label
            : rel.split('/').lastWhere((s) => s.isNotEmpty, orElse: () => rel));
  }
}

/// Où va un dossier qu'on demande à lier, d'après les racines déjà là.
///
///  - `same`: c'est déjà une racine — rien à faire;
///  - `inside`: il est SOUS une racine — un raccourci vers `(racine, relatif)`;
///  - `fresh`: une racine neuve, et [LinkPlan.children] nomme les racines
///    existantes qu'elle CONTIENT: elles deviennent ses raccourcis (sinon
///    leurs fichiers seraient indexés deux fois).
enum LinkPlanKind { same, inside, fresh }

class LinkPlan {
  final LinkPlanKind kind;
  final String? rootId;
  /// `inside`: relatif portable terminé par '/'.
  final String? relDir;
  /// `fresh`: `(id de la racine contenue, son relatif terminé par '/')`.
  final List<(String, String)> children;
  const LinkPlan(this.kind,
      {this.rootId, this.relDir, this.children = const []});
}

/// Pur. [roots] = `(id, chemin)` des racines existantes.
LinkPlan planLink(String path, List<(String, String)> roots, {p.Context? ctx}) {
  final c = ctx ?? p.context;
  for (final (id, root) in roots) {
    if (c.equals(path, root)) return LinkPlan(LinkPlanKind.same, rootId: id);
    if (c.isWithin(root, path)) {
      return LinkPlan(LinkPlanKind.inside,
          rootId: id,
          relDir: '${portableRelative(path, from: root, ctx: c)}/');
    }
  }
  return LinkPlan(LinkPlanKind.fresh, children: [
    for (final (id, root) in roots)
      if (c.isWithin(path, root))
        (id, '${portableRelative(root, from: path, ctx: c)}/'),
  ]);
}

/// Plafond du cache des archives dépliées des dossiers liés. Au-delà, les
/// plus anciennement jouées partent — elles se re-déplient à la demande.
const int kArchiveCacheBytes = 2 * 1024 * 1024 * 1024;

/// Une extraction passée depuis moins longtemps que ça n'est jamais retirée:
/// c'est ce qui joue, ou ce qu'on vient de préparer pour la suite.
const Duration kArchiveCacheGrace = Duration(minutes: 10);

/// Un dossier d'extraction, sa taille, et quand il a servi pour la dernière
/// fois.
class ArchiveExtraction {
  final String path;
  final int bytes;
  final DateTime lastUsed;
  const ArchiveExtraction(this.path, this.bytes, this.lastUsed);
}

/// Les dossiers à retirer pour revenir sous [limit], du plus anciennement
/// utilisé au plus récent. Jamais ceux de [keep], ni ceux utilisés depuis
/// moins de [grace]: mieux vaut dépasser le plafond que retirer ce qui joue.
/// Pur.
List<String> archiveExtractionsToEvict(
  List<ArchiveExtraction> dirs, {
  required int limit,
  required DateTime now,
  Set<String> keep = const {},
  Duration grace = kArchiveCacheGrace,
}) {
  var total = dirs.fold<int>(0, (a, d) => a + d.bytes);
  if (total <= limit) return const [];
  final byAge = List.of(dirs)..sort((a, b) => a.lastUsed.compareTo(b.lastUsed));
  final out = <String>[];
  for (final d in byAge) {
    if (total <= limit) break;
    if (keep.contains(d.path)) continue;
    if (now.difference(d.lastUsed) < grace) continue;
    out.add(d.path);
    total -= d.bytes;
  }
  return out;
}

/// Une ligne de la table des noms.
class LinkedEntry {
  final String rootId;
  /// Relatif PORTABLE ('/') à la racine.
  final String relPath;
  final int? size;
  final int? mtimeMs;
  const LinkedEntry(this.rootId, this.relPath, {this.size, this.mtimeMs});
  String get name => relPath.split('/').last;
}

/// Les extensions qu'on INDEXE: ce que les moteurs jouent, les archives qu'on
/// sait ouvrir, les playlists. Le reste (readme, images) n'entre pas dans la
/// table: la recherche porte sur de la musique. Un nom à préfixe Amiga
/// (`mdat.x`) se reconnaît à son PREMIER segment, règle du projet.
/// Les COMPAGNONS (`.2sflib`, `.psflib`, kits `.sm1`…) en sont retirés: ils
/// ne se jouent pas seuls, le moteur les trouve sur le disque, et la mise en
/// scène Android lit le dossier réel, pas cette table.
final Set<String> _kIndexedExts = {
  for (final e in kEngines) ...e.formats.map((x) => x.toLowerCase()),
  ...RewampDb.kLocalArchiveExts.map((x) => x.toLowerCase()),
  'm3u', 'm3u8',
}.difference(kCompanionOnlyExts);

/// Un voisin dans le dossier d'un fichier SAF (Android).
class SafSibling {
  final String name;
  final int size;
  final bool isDir;
  const SafSibling(this.name, {this.size = 0, this.isDir = false});
}

/// Les fichiers du dossier à mettre en scène pour que [fileName] joue — pure,
/// testée (local_roots_test.dart).
///
/// Dossier petit (≤ [wholeDirBytes]): TOUT, sous-dossiers exclus. C'est la
/// règle sûre — les conventions de compagnons sont innombrables (UADE seul en
/// a des dizaines) et un dossier de musique pèse rarement plus.
/// Dossier gros: le fichier, puis ce que les moteurs vont chercher par NOM —
///   * même radical au sens Amiga (`mdat.x` ↔ `smpl.x`: même partie APRÈS le
///     premier point) ou au sens courant (`a.mdx` ↔ `a.pdx`: même partie
///     AVANT le dernier point);
///   * les bibliothèques PSF (`*.psflib`, `*.2sflib`… — toute extension en
///     `lib`), partagées par le dossier;
///   * les playlists et descripteurs voisins (`.m3u`, `.m3u8`, `.txth`).
List<String> stagingSetFor(String fileName, List<SafSibling> siblings,
    {int wholeDirBytes = 32 * 1024 * 1024, Set<String>? exts}) {
  final files = [for (final s in siblings) if (!s.isDir) s];
  final total = files.fold<int>(0, (a, s) => a + (s.size > 0 ? s.size : 0));
  if (total <= wholeDirBytes) {
    final all = [for (final s in files) s.name];
    if (!all.contains(fileName)) all.insert(0, fileName);
    return all;
  }
  String afterFirstDot(String n) {
    final i = n.indexOf('.');
    return i < 0 ? '' : n.substring(i + 1).toLowerCase();
  }
  String beforeLastDot(String n) {
    final i = n.lastIndexOf('.');
    return i <= 0 ? n.toLowerCase() : n.substring(0, i).toLowerCase();
  }
  String extOf(String n) {
    final i = n.lastIndexOf('.');
    return i < 0 ? '' : n.substring(i + 1).toLowerCase();
  }
  // ⚠️ Un nom Amiga porte son FORMAT avant le point (`mdat.monkey island`):
  // sa partie « avant le dernier point » est `mdat`, partagée par TOUS les
  // modules du dossier — la règle du radical courant les ramassait tous.
  // Forme préfixe = premier segment connu comme format, dernier non.
  final known = exts ?? _kIndexedExts;
  final lower = fileName.toLowerCase();
  final firstDot = lower.indexOf('.');
  final prefixForm = firstDot > 0 &&
      known.contains(lower.substring(0, firstDot)) &&
      !known.contains(extOf(fileName));
  final amiga = afterFirstDot(fileName);
  final stem = beforeLastDot(fileName);
  final out = <String>[fileName];
  for (final s in files) {
    if (s.name == fileName) continue;
    final ext = extOf(s.name);
    final keep = (amiga.isNotEmpty && afterFirstDot(s.name) == amiga) ||
        (!prefixForm && beforeLastDot(s.name) == stem) ||
        ext.endsWith('lib') ||
        ext == 'm3u' || ext == 'm3u8' || ext == 'txth';
    if (keep) out.add(s.name);
  }
  return out;
}

/// Le lot MINIMAL à mettre en scène pour que [fileName] joue — pure, testée.
/// C'est la règle du geste « lire CE fichier » (rewamp-app#1): copier un
/// dossier entier pour un `.mod` faisait attendre l'utilisateur pour rien.
///
/// Le fichier, plus ses compagnons ÉVIDENTS:
///   * nom à PRÉFIXE Amiga (`mdat.x`): tout ce qui partage la partie après le
///     premier point (`smpl.x`);
///   * sinon: même partie avant le dernier point (`a.mdx` ↔ `a.pdx`,
///     `game.nsf` ↔ `game.m3u`), et ce qui s'accroche au nom entier
///     (`a.mus.txth`);
///   * `.mini*` (minipsf, mini2sf, minigsf…): les bibliothèques `*lib` du
///     dossier — elles portent le nom du JEU, rien ne les relie au morceau;
///   * les descripteurs `.txth` et les playlists globales `!*.m3u`.
/// Tout le reste — une banque partagée d'un autre nom, une casse différente —
/// est rattrapé APRÈS le chargement: le moteur dit ce qu'il a demandé sans le
/// trouver ([missedStagingMatches], LocalRoots.stageMissed).
List<String> minimalStagingSetFor(String fileName, List<SafSibling> siblings,
    {Set<String>? exts}) {
  final known = exts ?? _kIndexedExts;
  final lower = fileName.toLowerCase();
  String extOf(String n) {
    final i = n.lastIndexOf('.');
    return i < 0 ? '' : n.substring(i + 1);
  }
  final firstDot = lower.indexOf('.');
  final lastDot = lower.lastIndexOf('.');
  final ext = extOf(lower);
  final prefixForm = firstDot > 0 &&
      known.contains(lower.substring(0, firstDot)) &&
      !known.contains(ext);
  final amiga = firstDot < 0 ? '' : lower.substring(firstDot + 1);
  final stem = lastDot <= 0 ? lower : lower.substring(0, lastDot);
  final out = <String>[fileName];
  for (final s in siblings) {
    if (s.isDir || s.name == fileName) continue;
    final n = s.name.toLowerCase();
    final e = extOf(n);
    final d = n.indexOf('.');
    final l = n.lastIndexOf('.');
    final keep = prefixForm
        ? (amiga.isNotEmpty && d >= 0 && n.substring(d + 1) == amiga)
        : ((l > 0 && n.substring(0, l) == stem) || n.startsWith('$lower.'));
    if (keep ||
        (ext.startsWith('mini') && e.endsWith('lib')) ||
        e == 'txth' ||
        (n.startsWith('!') && (e == 'm3u' || e == 'm3u8'))) {
      out.add(s.name);
    }
  }
  return out;
}

/// Parmi les noms que le moteur a demandés sans les trouver ([missed], noms
/// nus), ceux que le dossier RÉEL possède — pure, testée. La casse est
/// indifférente (SoundPlayer écrit `SMP.` en dur, modland livre `smp.`) et
/// `-` vaut `_` (mdxplay compare ainsi le nom du `.pdx`). Rend les noms tels
/// que le dossier les écrit.
List<String> missedStagingMatches(
    Iterable<String> missed, List<SafSibling> siblings) {
  String fold(String n) => n.toLowerCase().replaceAll('-', '_');
  final want = {for (final m in missed) fold(m)};
  return [
    for (final s in siblings)
      if (!s.isDir && want.contains(fold(s.name))) s.name,
  ];
}

/// `.nom.ext.icloud` → `nom.ext` (espace réservé iCloud), sinon null. Pur.
String? icloudPlaceholderName(String name) {
  if (!name.startsWith('.') || !name.endsWith('.icloud')) return null;
  final inner = name.substring(1, name.length - '.icloud'.length);
  return inner.isEmpty ? null : inner;
}

/// Pur, pour les tests et l'isolate de parcours.
bool isIndexedFileName(String name, {Set<String>? exts}) {
  final set = exts ?? _kIndexedExts;
  final lower = name.toLowerCase();
  final dot = lower.lastIndexOf('.');
  if (dot > 0 && dot < lower.length - 1 && set.contains(lower.substring(dot + 1))) {
    return true;
  }
  final first = lower.indexOf('.');
  return first > 0 && set.contains(lower.substring(0, first));
}

class LocalRoots extends ChangeNotifier {
  LocalRoots._();
  static final LocalRoots instance = LocalRoots._();

  static const _channel = MethodChannel('rewamp/bookmarks');
  static const _saf = MethodChannel('rewamp/saf_roots');

  /// Android: lecture des racines SAF EN PLACE par le moteur (couche
  /// `--wrap` de `src/android/rewamp_vfs_android.cpp`), posée par AppShell.
  /// Sans elle (ou `--dart-define=REWAMP_SAF_DIRECT=false`), mise en scène
  /// par copie comme avant.
  static bool Function()? vfsAvailable;
  static void Function(String dir, String? uri)? vfsSetRoot;
  static const bool kSafDirectRead =
      bool.fromEnvironment('REWAMP_SAF_DIRECT', defaultValue: true);

  bool get _direct =>
      Platform.isAndroid && kSafDirectRead && (vfsAvailable?.call() ?? false);

  /// Racines déjà publiées au moteur: dossier de mise en scène → URI.
  final _vfsPublished = <String, String>{};

  void _publishVfs() {
    final set = vfsSetRoot;
    if (set == null || !_direct) return;
    final want = <String, String>{
      for (final r in _roots)
        if (r.kind == LocalRootKind.saf && r.available && r.bookmark != null)
          r.path: r.bookmark!,
    };
    for (final d in _vfsPublished.keys.toList()) {
      if (want[d] != _vfsPublished[d]) {
        set(d, null);
        _vfsPublished.remove(d);
      }
    }
    for (final e in want.entries) {
      if (_vfsPublished[e.key] == e.value) continue;
      set(e.key, e.value);
      _vfsPublished[e.key] = e.value;
    }
  }

  @override
  void notifyListeners() {
    _publishVfs();
    super.notifyListeners();
  }

  /// Taille maximale du cache de mise en scène Android (tous dossiers liés).
  static const int kSafCacheBytes = 500 * 1024 * 1024;

  /// Sous ce total, un dossier est mis en scène EN ENTIER: c'est la règle la
  /// plus sûre pour des compagnons aux conventions infinies (UADE), et elle
  /// couvre l'immense majorité des dossiers de musique.
  static const int kStageWholeDirBytes = 32 * 1024 * 1024;

  /// Bureau, iOS et Android (arbre SAF + mise en scène).
  static bool get supported =>
      !kIsWeb &&
      (Platform.isLinux || Platform.isWindows || Platform.isMacOS ||
          Platform.isIOS || Platform.isAndroid);

  /// iOS: le dossier `Documents` de l'app est VISIBLE dans Fichiers (« Sur mon
  /// iPhone › Rewamp », `UIFileSharingEnabled`) et par câble dans le Finder.
  /// Ce qu'on y dépose se lit EN PLACE, comme un dossier lié — mais sans
  /// geste: c'est une racine IMPLICITE, toujours là, jamais persistée ni
  /// déliable, dont le chemin est recalculé à chaque lancement (l'UUID du
  /// conteneur change; l'identité, elle, est le relatif — inchangé).
  static const appFolderId = 'app-documents';

  /// Ce que l'app range ELLE-MÊME dans `Documents` sur iOS, à ne pas
  /// présenter comme les fichiers de l'utilisateur: le miroir du catalogue
  /// (`online/`), l'ancienne racine d'imports (`local/`), et la boîte de
  /// réception où iOS dépose les copies d'« Ouvrir avec » (`Inbox/`).
  static const _appFolderSkip = {'online', 'local', 'inbox'};

  bool isAppFolder(String rootId) => rootId == appFolderId;

  List<LocalRoot> _roots = const [];
  List<LocalRoot> get roots => _roots;

  List<LocalShortcut> _shortcuts = const [];
  /// Les raccourcis vers des sous-dossiers de racines liées (voir
  /// [LocalShortcut]), dans l'ordre où ils ont été posés.
  List<LocalShortcut> get shortcuts => _shortcuts;
  bool _loaded = false;

  /// Les parcours en cours, par racine — un seul à la fois par racine.
  final Set<String> _scanning = {};
  bool isScanning(String rootId) => _scanning.contains(rootId);

  /// Le parcours en cours de chaque racine, pour qui veut ATTENDRE sa fin
  /// ([ensureFresh]); rend vrai quand la table des noms a changé.
  final _scanJobs = <String, Future<bool>>{};

  // ── L'utilisateur d'abord (rewamp-app#1) ──────────────────────────────────
  // Un parcours ne doit jamais se mettre entre un geste et son résultat. Il
  // CÈDE tant qu'un morceau se charge ou qu'un fichier se met en scène: avant
  // de démarrer, et avant chaque lot écrit en base.

  /// Posé par la coquille: vrai tant qu'un morceau est en cours de chargement.
  static bool Function()? userBusy;
  int _staging = 0;
  bool get _busy => _staging > 0 || (userBusy?.call() ?? false);

  /// Attend que l'utilisateur n'attende plus rien — borné: un chargement qui
  /// n'en finit pas ne gèle pas l'index pour toujours.
  Future<void> _yieldToUser() async {
    for (var i = 0; i < 100 && _busy; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
  }

  /// Délai du parcours de LANCEMENT: le démarrage (base, file restaurée,
  /// accueil, premier morceau) passe d'abord. L'écran d'une racine et la
  /// recherche n'attendent pas ce délai: ils rafraîchissent à la demande.
  static const kLaunchScanDelay = Duration(seconds: 20);

  /// Âge au-delà duquel un retour au premier plan reparcourt une racine.
  static const kResumeScanGap = Duration(hours: 1);

  /// Âge au-delà duquel une RECHERCHE reparcourt avant de se fier à l'index.
  static const kSearchScanGap = Duration(minutes: 10);
  Timer? _launchTimer;

  static Future<File> _file() async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, 'local_roots.json'));
  }

  /// Au démarrage, après `initLibraryRoots()`: lit la liste et, sur macOS,
  /// rouvre chaque signet. Une racine qu'on ne peut pas rouvrir reste LISTÉE
  /// (grisée) — ses ♥ et playlists ne disparaissent pas parce qu'un disque
  /// n'est pas branché.
  /// iOS: Fichiers › Sur mon iPhone ne montre le dossier d'une app que si son
  /// `Documents` contient quelque chose (constaté: invisible tant que rien n'a
  /// été téléchargé, rewamp-app#6). Au premier lancement on y pose un dossier
  /// « My Music » et un court fichier texte, au nom traduit, qui dit d'y mettre
  /// sa musique. UNE fois par installation (marqueur dans le dossier de
  /// support): ce que l'utilisateur efface ne revient pas. Le texte n'entre pas
  /// dans la bibliothèque (le parcours n'indexe que le jouable).
  static Future<void> _seedAppFolder(Directory docs) async {
    try {
      final marker = File(p.join(
          (await getApplicationSupportDirectory()).path, 'documents_seeded'));
      if (await marker.exists()) return;
      await Directory(p.join(docs.path, 'My Music')).create(recursive: true);
      final l10n = lookupAppLocalizations(resolveAppLocale(
          PlatformDispatcher.instance.locale,
          AppLocalizations.supportedLocales));
      final hint = l10n.iosDocumentsHint.replaceAll(RegExp(r'[/:\\]'), ' ').trim();
      final note = File(p.join(docs.path, '$hint.txt'));
      if (!await note.exists()) await note.writeAsString('$hint\n');
      await marker.create(recursive: true);
    } catch (e) {
      debugPrint('[roots] dossier Documents: $e');
    }
  }

  Future<void> init() async {
    if (_loaded || !supported) return;
    _loaded = true;
    try {
      archivesBase ??= p.join(
          (await getApplicationCacheDirectory()).path, kLinkedArchivesDir);
    } catch (_) {}
    try {
      final f = await _file();
      if (await f.exists()) {
        final j = jsonDecode(await f.readAsString());
        final list = (j is Map ? j['roots'] : null);
        if (list is List) {
          final out = <LocalRoot>[];
          for (final e in list) {
            if (e is! Map) continue;
            final r = LocalRoot.fromJson(e.cast<String, dynamic>());
            if (r != null) out.add(r);
          }
          _roots = out;
        }
        final cuts = (j is Map ? j['shortcuts'] : null);
        if (cuts is List) {
          _shortcuts = [
            for (final e in cuts)
              if (e is Map)
                if (LocalShortcut.fromJson(e.cast<String, dynamic>())
                    case final s?)
                  s,
          ];
        }
      }
    } catch (e) {
      debugPrint('[roots] lecture: $e');
    }
    final resolved = <LocalRoot>[];
    for (final r in _roots) {
      if (r.id == appFolderId) continue; // implicite: jamais lue du fichier
      resolved.add(await _reopen(r));
    }
    if (Platform.isIOS) {
      try {
        final docs = await getApplicationDocumentsDirectory();
        await _seedAppFolder(docs);
        resolved.insert(0, LocalRoot(
          id: appFolderId,
          kind: LocalRootKind.folder,
          label: 'Rewamp',
          path: docs.path,
          addedAt: DateTime.fromMillisecondsSinceEpoch(0),
        ));
      } catch (_) {}
    }
    _roots = resolved;
    notifyListeners();
    // Ce qui a changé dans chaque racine depuis le dernier lancement (dont
    // Fichiers › Rewamp sur iOS) — mais PAS pendant le démarrage, et une
    // racine après l'autre: l'écran montre l'instantané précédent en
    // attendant, et quiconque a besoin d'un contenu à jour avant (écran d'une
    // racine, recherche) le demande lui-même.
    _launchTimer = Timer(kLaunchScanDelay, () async {
      for (final r in List.of(_roots)) {
        if (r.available && !_scannedAt.containsKey(r.id)) await scan(r.id);
      }
    });
  }

  /// Dernier parcours LANCÉ, par racine. La table des noms est un INSTANTANÉ:
  /// sans parcours, ce qu'on a ajouté au dossier depuis n'existe pas pour
  /// l'app (constaté sur macOS le 2026-11-14 avec ~/Downloads lié: seuls le
  /// geste de liaison et « Reparcourir » parcouraient une racine du bureau).
  final _scannedAt = <String, DateTime>{};
  final _again = <String>{};

  /// Reparcourt [rootId] si son dernier parcours date de plus de [minGap].
  void refresh(String rootId, {Duration minGap = const Duration(seconds: 30)}) {
    if (byId(rootId) == null) return;
    // Pendant un parcours, ce qui change peut lui échapper: on en refera un.
    if (_scanning.contains(rootId)) {
      _again.add(rootId);
      return;
    }
    final last = _scannedAt[rootId];
    if (last != null && DateTime.now().difference(last) < minGap) return;
    unawaited(scan(rootId));
  }

  /// Retour au premier plan: des fichiers ont pu arriver (Fichiers › Rewamp
  /// sur iOS, un téléchargement dans un dossier lié du bureau). Borné: pas
  /// plus d'un parcours par 30 s et par racine, un aller-retour rapide ne
  /// relance rien.
  void onResumed() {
    // Pas avant le parcours de lancement: reprendre l'app dans ses vingt
    // premières secondes ne doit pas l'avancer.
    if (_launchTimer?.isActive ?? false) return;
    for (final r in List.of(_roots)) {
      // Fichiers › Rewamp (iOS) est le dossier où l'on vient de déposer
      // quelque chose avant de revenir: il garde son délai court. Les autres
      // sont rafraîchis à la demande (écran, recherche), le retour au premier
      // plan n'est qu'un filet.
      refresh(r.id,
          minGap: r.id == appFolderId
              ? const Duration(seconds: 30)
              : kResumeScanGap);
    }
  }

  /// Pour la RECHERCHE: reparcourt les racines dont l'index a plus de
  /// [maxAge], attend la fin des parcours et rend vrai si la table a changé —
  /// l'appelant relance alors sa requête. Les résultats de l'index courant
  /// s'affichent AVANT: ceci ne retarde rien. Dans le délai, rend faux tout
  /// de suite.
  Future<bool> ensureFresh({Duration maxAge = kSearchScanGap}) async {
    final jobs = <Future<bool>>[];
    for (final r in List.of(_roots)) {
      if (!r.available) continue;
      final running = _scanJobs[r.id];
      if (running != null) {
        jobs.add(running);
        continue;
      }
      final last = _scannedAt[r.id];
      if (last != null && DateTime.now().difference(last) < maxAge) continue;
      jobs.add(scan(r.id));
    }
    if (jobs.isEmpty) return false;
    return (await Future.wait(jobs)).any((c) => c);
  }

  /// Dossiers d'un niveau où le dernier rafraîchissement n'a trouvé AUCUN
  /// fichier indexable: la table ne les connaît pas (elle ne porte que des
  /// fichiers), et sans cette mémoire chaque ouverture du niveau les
  /// reparcourrait comme « nouveaux ». Vidée par un parcours complet.
  final _emptyDirs = <String>{};
  final _levelJobs = <String>{};

  /// À la DEMANDE: aligne la table sur le contenu réel d'UN niveau — celui
  /// qu'on regarde. Une seule lecture de dossier: ses fichiers sont comparés à
  /// la table, un sous-dossier inconnu est parcouru (lui seul), un sous-dossier
  /// disparu est retiré. Ce qui a changé PLUS BAS se verra en y entrant, ou au
  /// prochain parcours complet. [relDir]: '' ou terminé par '/'.
  Future<void> refreshLevel(String rootId, String relDir) async {
    final r = byId(rootId);
    if (r == null || !r.available) return;
    final key = '$rootId|$relDir';
    // Un parcours complet en cours couvre ce niveau; il en refera un s'il a
    // pu manquer un changement.
    if (_scanning.contains(rootId)) {
      _again.add(rootId);
      return;
    }
    if (!_levelJobs.add(key)) return;
    try {
      final exts = Set<String>.of(_kIndexedExts);
      final files = <LinkedEntry>[];
      final dirs = <String>{};
      if (r.kind == LocalRootKind.saf) {
        final list = await _saf.invokeListMethod<dynamic>('listDir', {
          'uri': r.bookmark,
          'rel': relDir.isEmpty ? '' : relDir.substring(0, relDir.length - 1),
        });
        if (list == null) return; // dossier disparu: le parcours complet tranchera
        for (final e in list) {
          if (e is! Map || e['name'] is! String) continue;
          final name = e['name'] as String;
          if (e['dir'] == true) {
            dirs.add(name);
          } else if (isIndexedFileName(name, exts: exts)) {
            files.add(LinkedEntry('', '$relDir$name',
                size: (e['size'] as num?)?.toInt(),
                mtimeMs: (e['mtime'] as num?)?.toInt()));
          }
        }
      } else {
        final skip = (r.id == appFolderId && relDir.isEmpty)
            ? _appFolderSkip
            : const <String>{};
        final level = await _runLevel(r.path, relDir, exts, skip);
        if (level == null) return;
        files.addAll(level.$1);
        dirs.addAll(level.$2);
      }
      final db = LocalDb.instance;
      await _yieldToUser();
      await db.syncLinkedEntries(rootId, files,
          underDir: relDir, directOnly: true);
      final (known, _) = await db.linkedEntriesUnder(rootId, relDir);
      for (final gone in known.keys.where((d) => !dirs.contains(d))) {
        await db.syncLinkedEntries(rootId, const [], underDir: '$relDir$gone/');
      }
      final fresh = [
        for (final d in dirs)
          if (!known.containsKey(d) && !_emptyDirs.contains('$key$d')) d,
      ];
      if (fresh.isEmpty) return;
      if (r.kind == LocalRootKind.saf) {
        // Le parcours natif ne sait partir que de la racine de l'arbre.
        refresh(rootId, minGap: Duration.zero);
        return;
      }
      for (final d in fresh) {
        final port = ReceivePort();
        final sub = await _runWalk(r.path, exts, const {}, port.sendPort,
            start: '$relDir$d/');
        port.close();
        if (sub.isEmpty) {
          _emptyDirs.add('$key$d');
          continue;
        }
        await _yieldToUser();
        await db.syncLinkedEntries(rootId, sub, underDir: '$relDir$d/');
      }
    } catch (e) {
      debugPrint('[roots] niveau ${r.label}/$relDir: $e');
    } finally {
      _levelJobs.remove(key);
    }
  }

  /// Le contenu d'UN dossier (fichiers indexables, noms des sous-dossiers),
  /// hors de l'isolate principal. null = dossier illisible ou disparu.
  static Future<(List<LinkedEntry>, List<String>)?> _runLevel(String root,
          String relDir, Set<String> exts, Set<String> skipTop) =>
      Isolate.run(() {
        final files = <LinkedEntry>[];
        final dirs = <String>[];
        List<FileSystemEntity> children;
        try {
          children = Directory(joinPortable(root, relDir))
              .listSync(followLinks: false);
        } catch (_) {
          return null;
        }
        for (final e in children) {
          var name = p.basename(e.path);
          if (e is Directory) {
            if (name.startsWith('.') || skipTop.contains(name.toLowerCase())) {
              continue;
            }
            dirs.add(name);
          } else if (e is File) {
            final placeholder = icloudPlaceholderName(name);
            if (placeholder != null) {
              name = placeholder;
            } else if (name.startsWith('.')) {
              continue;
            }
            if (!isIndexedFileName(name, exts: exts)) continue;
            FileStat? st;
            if (placeholder == null) {
              try { st = e.statSync(); } catch (_) {}
            }
            files.add(LinkedEntry('', '$relDir$name',
                size: st?.size, mtimeMs: st?.modified.millisecondsSinceEpoch));
          }
        }
        return (files, dirs);
      });

  Future<LocalRoot> _reopen(LocalRoot r) async {
    if (r.kind == LocalRootKind.saf) {
      // Android: la permission d'arbre persistée tient-elle encore ? (Elle
      // part si l'utilisateur la retire, ou si le fournisseur disparaît.)
      try {
        final ok = await _saf.invokeMethod<bool>(
            'hasPermission', {'uri': r.bookmark});
        return r.copyWith(available: ok == true);
      } catch (_) {
        return r.copyWith(available: false);
      }
    }
    if (r.kind == LocalRootKind.bookmark && r.bookmark != null) {
      try {
        final res = await _channel.invokeMapMethod<String, dynamic>(
            'resolve', {'bookmark': base64Decode(r.bookmark!)});
        final path = res?['path'] as String?;
        if (path != null && path.isNotEmpty) {
          // Signet « périmé » (dossier déplacé): macOS l'a quand même résolu,
          // on en refait un frais pour la prochaine fois.
          String? fresh;
          if (res?['stale'] == true) fresh = await _makeBookmark(path);
          return r.copyWith(path: path, available: true, bookmark: fresh);
        }
      } catch (e) {
        debugPrint('[roots] signet ${r.label}: $e');
      }
      return r.copyWith(available: false);
    }
    return r.copyWith(available: await Directory(r.path).exists());
  }

  Future<String?> _makeBookmark(String path) async {
    try {
      final bytes =
          await _channel.invokeMethod<Uint8List>('create', {'path': path});
      return bytes == null ? null : base64Encode(bytes);
    } catch (e) {
      debugPrint('[roots] création du signet: $e');
      return null;
    }
  }

  Future<void> _save() async {
    try {
      final f = await _file();
      await f.writeAsString(jsonEncode({
        'v': 1,
        'roots': [
          for (final r in _roots)
            if (r.id != appFolderId) r.toJson(),
        ],
        'shortcuts': [for (final s in _shortcuts) s.toJson()],
      }), flush: true);
    } catch (e) {
      debugPrint('[roots] écriture: $e');
    }
  }

  /// Lie [path]. Déjà lié ⇒ rend l'existante. SOUS une racine liée ⇒ pose un
  /// RACCOURCI vers ce sous-dossier et rend sa racine ([LocalShortcut]): le
  /// dossier apparaît dans la liste sans que ses fichiers changent d'identité.
  /// Une racine neuve qui CONTIENT des racines existantes les absorbe: elles
  /// deviennent ses raccourcis ([_absorb]).
  Future<LocalRoot> link(String path, {String? label}) async {
    final norm = p.normalize(path);
    final plan = planLink(norm, [for (final r in _roots) (r.id, r.path)]);
    if (plan.kind != LinkPlanKind.fresh) {
      final existing = byId(plan.rootId!)!;
      if (plan.kind == LinkPlanKind.inside) {
        await addShortcut(LocalShortcut(
            rootId: existing.id,
            relDir: plan.relDir!,
            label: label ?? p.basename(norm)));
      }
      return existing;
    }
    String? bookmark;
    var kind = LocalRootKind.folder;
    if (Platform.isMacOS || Platform.isIOS) {
      // Pendant la portée du sélecteur: c'est là que le signet peut naître.
      bookmark = await _makeBookmark(norm);
      if (bookmark != null) kind = LocalRootKind.bookmark;
    }
    var root = LocalRoot(
      id: _newId(),
      kind: kind,
      label: label ?? (p.basename(norm).isEmpty ? norm : p.basename(norm)),
      path: norm,
      bookmark: bookmark,
      addedAt: DateTime.now(),
    );
    // Rouvert TOUT DE SUITE par son signet: la portée du sélecteur se
    // referme dès que l'appelant rend la main (withPickedFolder), et sur iOS
    // le parcours qui suit lirait alors une liste VIDE sans lever.
    if (kind == LocalRootKind.bookmark) root = await _reopen(root);
    _roots = [..._roots, root];
    for (final (childId, rel) in plan.children) {
      await _absorb(childId, into: root, relDir: rel);
    }
    await _save();
    notifyListeners();
    unawaited(scan(root.id));
    return root;
  }

  /// Pose [s] s'il n'existe pas déjà (même racine, même dossier).
  Future<void> addShortcut(LocalShortcut s) async {
    if (_shortcuts
        .any((x) => x.rootId == s.rootId && x.relDir == s.relDir)) {
      return;
    }
    _shortcuts = [..._shortcuts, s];
    await _save();
    notifyListeners();
  }

  /// Retire un raccourci. Rien d'autre ne bouge: les fichiers sont ceux de la
  /// racine, qui reste liée.
  Future<void> removeShortcut(LocalShortcut s) async {
    _shortcuts = [
      for (final x in _shortcuts)
        if (x.rootId != s.rootId || x.relDir != s.relDir) x,
    ];
    await _save();
    notifyListeners();
  }

  /// Le chemin natif du dossier d'un raccourci, ou null si sa racine n'est plus.
  String? shortcutPath(LocalShortcut s) {
    final r = byId(s.rootId);
    return r == null ? null : joinPortable(r.path, s.relDir);
  }

  /// La racine [childId] se retrouve SOUS la racine neuve [into] (on vient de
  /// lier son parent): elle devient un raccourci de celle-ci. Laisser les deux
  /// indexerait ses fichiers deux fois.
  ///
  /// Ses fichiers ne bougent pas, donc les chemins stockés non plus. Seules
  /// suivent les choses nommées par l'ID de la racine: ses propres raccourcis,
  /// et les extractions d'archives (`linked_archives/<id>/…`), déplacées sous
  /// la nouvelle racine avec les chemins qui les désignent.
  Future<void> _absorb(String childId,
      {required LocalRoot into, required String relDir}) async {
    final child = byId(childId);
    if (child == null || child.id == appFolderId) return;
    _roots = [for (final x in _roots) if (x.id != childId) x];
    _shortcuts = [
      for (final s in _shortcuts)
        s.rootId == childId
            ? LocalShortcut(
                rootId: into.id, relDir: '$relDir${s.relDir}', label: s.label)
            : s,
      LocalShortcut(rootId: into.id, relDir: relDir, label: child.label),
    ];
    try {
      await LocalDb.instance.deleteLinkedEntries(childId);
    } catch (_) {}
    final base = archivesBase;
    if (base != null) {
      final from = p.join(base, childId);
      final to = joinPortable(p.join(base, into.id),
          relDir.substring(0, relDir.length - 1));
      try {
        if (await Directory(from).exists() && !await Directory(to).exists()) {
          await Directory(p.dirname(to)).create(recursive: true);
          await Directory(from).rename(to);
        }
        await LocalDb.instance.rewriteLocalPathPrefix(
            from: from, to: to, importsRoot: from,
            isDirectory: true, rewriteRelative: false);
        await rewriteQueueFilePaths(from, to);
      } catch (e) {
        debugPrint('[roots] extractions de ${child.label}: $e');
      }
    }
    if (child.kind == LocalRootKind.bookmark) {
      try {
        await _channel.invokeMethod('release', {'path': child.path});
      } catch (_) {}
    }
  }

  /// Android: le sélecteur d'ARBRE du système, permission persistée. Le
  /// `path` de la racine est son dossier de MISE EN SCÈNE dans le cache —
  /// c'est là que les fichiers deviennent des chemins pour le moteur, et c'est
  /// ce qui rend tout le reste (identité, relatif, recherche) identique aux
  /// autres plateformes. L'URI de l'arbre voyage dans `bookmark`.
  Future<LocalRoot?> linkSaf() async {
    Map<String, dynamic>? res;
    try {
      res = await _saf.invokeMapMethod<String, dynamic>('pick');
    } catch (e) {
      debugPrint('[roots] sélecteur SAF: $e');
      return null;
    }
    final uri = res?['uri'] as String?;
    if (uri == null || uri.isEmpty) return null;
    for (final r in _roots) {
      if (r.kind == LocalRootKind.saf && r.bookmark == uri) return r;
    }
    final id = _newId();
    final cache = await getApplicationCacheDirectory();
    final root = LocalRoot(
      id: id,
      kind: LocalRootKind.saf,
      label: (res?['label'] as String?) ?? 'Android',
      path: p.join(cache.path, 'roots', id),
      bookmark: uri,
      addedAt: DateTime.now(),
    );
    _roots = [..._roots, root];
    await _save();
    notifyListeners();
    unawaited(scan(root.id));
    return root;
  }

  /// Délie: la table des noms part, la portée est relâchée. Rien sur le
  /// disque, rien dans la bibliothèque — une entrée ♥ qui nommait ce dossier
  /// devient « sur un autre appareil » jusqu'à ce qu'il soit relié.
  Future<void> unlink(String id) async {
    final r = byId(id);
    if (r == null || r.id == appFolderId) return;
    _roots = [for (final x in _roots) if (x.id != id) x];
    // Ses raccourcis partent avec elle: ils ne désignent plus rien.
    _shortcuts = [for (final s in _shortcuts) if (s.rootId != id) s];
    await _save();
    notifyListeners();
    try {
      await LocalDb.instance.deleteLinkedEntries(id);
    } catch (_) {}
    if (r.kind == LocalRootKind.bookmark) {
      try {
        await _channel.invokeMethod('release', {'path': r.path});
      } catch (_) {}
    }
    if (r.kind == LocalRootKind.saf) {
      try {
        await _saf.invokeMethod('release', {'uri': r.bookmark});
      } catch (_) {}
      // Le cache de mise en scène est à NOUS: il part avec la racine.
      try {
        final d = Directory(r.path);
        if (await d.exists()) await d.delete(recursive: true);
      } catch (_) {}
    }
  }

  Future<void> rename(String id, String label) async {
    final t = label.trim();
    if (t.isEmpty) return;
    _roots = [for (final x in _roots) x.id == id ? x.copyWith(label: t) : x];
    await _save();
    notifyListeners();
  }

  LocalRoot? byId(String id) {
    for (final r in _roots) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// La racine qui CONTIENT [absolute] (ou l'est), sinon null.
  LocalRoot? rootOf(String absolute, {p.Context? ctx}) {
    final c = ctx ?? p.context;
    for (final r in _roots) {
      if (c.equals(absolute, r.path) || c.isWithin(r.path, absolute)) return r;
    }
    return null;
  }

  /// `(racine, relatif portable)` pour un chemin sous une racine liée.
  (LocalRoot, String)? relPathOf(String absolute, {p.Context? ctx}) {
    final r = rootOf(absolute, ctx: ctx);
    if (r == null) return null;
    return (r, portableRelative(absolute, from: r.path, ctx: ctx));
  }

  // ── Archives d'un dossier lié ────────────────────────────────────────────
  //
  // Une archive ne se lit pas en place: elle est dépliée dans le cache. Son
  // dossier d'extraction est DÉTERMINISTE et nomme sa racine et son archive:
  //
  //   <cache>/linked_archives/<id de racine>/<relatif>/x.zip!/<membre>
  //
  // Le chemin d'un membre suffit donc à tout retrouver quand le cache a été
  // vidé (par l'OS ou par nous): l'archive à re-déplier, sa présence, et une
  // identité qui ne dépend pas du cache — le relatif `<relatif>/x.zip!/<membre>`
  // à la racine, le même sur tous les appareils qui lient ce dossier. Le `!`
  // marque le segment de l'ARCHIVE: un dossier peut s'appeler `x.zip`.

  /// Nom du dossier, sous le cache de l'app.
  static const kLinkedArchivesDir = 'linked_archives';

  /// `<cache>/linked_archives` — posé par [init]; les tests le posent à la main.
  String? archivesBase;

  /// Où se déplie [archiveAbsolute] si elle vit sous une racine liée, sinon
  /// null (archive ouverte par le sélecteur, un dépôt…: l'ancien schéma).
  String? archiveExtractionDir(String archiveAbsolute, {p.Context? ctx}) {
    final c = ctx ?? p.context;
    final base = archivesBase;
    // rootOf, pas relPathOf: une archive DANS une archive dépliée garde
    // l'ancien schéma — dépliée ici, elle se mêlerait aux membres de l'autre.
    final root = rootOf(archiveAbsolute, ctx: c);
    if (base == null || root == null) return null;
    final rel = portableRelative(archiveAbsolute, from: root.path, ctx: c);
    if (rel.isEmpty || rel == '.') return null;
    return c.joinAll([base, root.id, ...'$rel!'.split('/')]);
  }

  /// Pour le chemin d'un membre (ou du dossier d'extraction lui-même):
  /// `(racine, relatif portable de l'ARCHIVE, relatif portable du MEMBRE dans
  /// l'archive)`. Null quand [absolute] n'est pas sous [archivesBase], que sa
  /// racine n'existe plus, ou qu'aucun segment ne porte le `!`.
  (LocalRoot, String, String)? archiveMemberOf(String absolute,
      {p.Context? ctx}) {
    final c = ctx ?? p.context;
    final base = archivesBase;
    if (base == null || !c.isWithin(base, absolute)) return null;
    final parts = portableRelative(absolute, from: base, ctx: c).split('/');
    if (parts.length < 2) return null;
    final root = byId(parts.first);
    if (root == null) return null;
    final i = parts.indexWhere((s) => s.length > 1 && s.endsWith('!'), 1);
    if (i < 0) return null;
    final last = parts[i];
    final archive = [
      ...parts.sublist(1, i),
      last.substring(0, last.length - 1),
    ].join('/');
    return (root, archive, parts.sublist(i + 1).join('/'));
  }

  /// Le relatif d'IDENTITÉ d'un membre: `<relatif de l'archive>!/<membre>`,
  /// à la racine — ce que le compte retient (ext_key, playlists). Null pour
  /// tout autre chemin.
  String? archiveMemberRel(String absolute, {p.Context? ctx}) {
    final m = archiveMemberOf(absolute, ctx: ctx);
    if (m == null || m.$3.isEmpty) return null;
    return '${m.$2}!/${m.$3}';
  }

  /// La taille d'une archive d'un dossier lié: celle du fichier s'il est sur
  /// le disque, sinon celle du dernier parcours (racine SAF lue en place: le
  /// chemin n'a pas d'existence pour `dart:io`). 0 = inconnue.
  Future<int> archiveSize(String archiveAbsolute) async {
    try {
      final f = File(archiveAbsolute);
      if (await f.exists()) return await f.length();
    } catch (_) {}
    final hit = relPathOf(archiveAbsolute);
    if (hit == null) return 0;
    try {
      return await LocalDb.instance.linkedEntrySize(hit.$1.id, hit.$2) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Le chemin natif de l'archive d'où vient le membre [absolute], ou null.
  String? archiveOfMember(String absolute, {p.Context? ctx}) {
    final m = archiveMemberOf(absolute, ctx: ctx);
    return m == null ? null : joinPortable(m.$1.path, m.$2, ctx: ctx);
  }

  /// Archives dont on a regardé la présence, et quand (mémo court: une liste
  /// de 2000 pistes en nomme quelques dizaines).
  final _archiveSeen = <String, (bool, DateTime)>{};

  /// Un membre d'archive absent du cache se RE-DÉPLIE à la lecture tant que
  /// son archive est joignable: il n'est ni « manquant » ni « sur un autre
  /// appareil ». ⚠️ Distinct de [isVirtuallyPresent], exprès: celui-là dit
  /// « le moteur peut l'ouvrir tel quel » ([readInPlace]), ce qui est faux
  /// ici — il faut d'abord re-déplier.
  bool isRestorableArchiveMember(String absolute) {
    final m = archiveMemberOf(absolute);
    if (m == null || !m.$1.available) return false;
    // Racine SAF: l'archive n'a pas d'existence sur disque avant sa mise en
    // scène; la racine joignable suffit, comme pour un fichier ordinaire.
    if (m.$1.kind == LocalRootKind.saf) return true;
    final archive = joinPortable(m.$1.path, m.$2);
    final now = DateTime.now();
    final seen = _archiveSeen[archive];
    if (seen != null && now.difference(seen.$2) < const Duration(seconds: 5)) {
      return seen.$1;
    }
    final here = File(archive).existsSync();
    _archiveSeen[archive] = (here, now);
    return here;
  }

  /// Marque l'extraction d'où vient le membre [absolute] comme utilisée
  /// MAINTENANT: l'élagage ([pruneArchiveExtractions]) part de la plus
  /// anciennement jouée. Sans effet pour tout autre chemin.
  Future<void> touchArchiveOfMember(String absolute) async {
    final dir = extractionDirOfMember(absolute);
    if (dir == null) return;
    try {
      final marker = File(p.join(dir, '.extracted'));
      if (await marker.exists()) await marker.setLastModified(DateTime.now());
    } catch (_) {}
  }

  /// Le dossier d'extraction (`…/x.zip!`) qui contient [absolute], ou null.
  String? extractionDirOfMember(String absolute, {p.Context? ctx}) {
    final c = ctx ?? p.context;
    final base = archivesBase;
    if (base == null || !c.isWithin(base, absolute)) return null;
    final parts = c.split(c.relative(absolute, from: base));
    final i = parts.indexWhere((s) => s.length > 1 && s.endsWith('!'), 1);
    if (i < 0) return null;
    return c.joinAll([base, ...parts.sublist(0, i + 1)]);
  }

  bool _pruningArchives = false;

  /// Ramène le cache des extractions sous [kArchiveCacheBytes] en retirant
  /// les archives les plus anciennement jouées. Rien n'est perdu: un membre
  /// retiré se re-déplie à la lecture ([isRestorableArchiveMember]). [keep] =
  /// des chemins (membres ou dossiers) à ne pas toucher — ce qui joue.
  Future<void> pruneArchiveExtractions({Iterable<String> keep = const []}) async {
    final base = archivesBase;
    if (base == null || _pruningArchives) return;
    _pruningArchives = true;
    try {
      final dirs = <ArchiveExtraction>[];
      Future<void> walk(Directory d) async {
        await for (final e in d.list(followLinks: false)) {
          if (e is! Directory) continue;
          if (!p.basename(e.path).endsWith('!')) {
            await walk(e);
            continue;
          }
          var size = 0;
          await for (final f in e.list(recursive: true, followLinks: false)) {
            if (f is File) {
              try { size += await f.length(); } catch (_) {}
            }
          }
          var used = DateTime.fromMillisecondsSinceEpoch(0);
          try {
            used = await File(p.join(e.path, '.extracted')).lastModified();
          } catch (_) {}
          dirs.add(ArchiveExtraction(e.path, size, used));
        }
      }
      final root = Directory(base);
      if (!await root.exists()) return;
      await walk(root);
      final kept = <String>{
        for (final k in keep)
          if (extractionDirOfMember(k) case final d?) d else k,
      };
      final gone = archiveExtractionsToEvict(dirs,
          limit: kArchiveCacheBytes, keep: kept, now: DateTime.now());
      for (final d in gone) {
        try {
          await Directory(d).delete(recursive: true);
        } catch (_) {}
      }
      if (gone.isNotEmpty) {
        debugPrint('[roots] cache d\'archives: ${gone.length} extraction(s) '
            'retirée(s)');
      }
    } catch (e) {
      debugPrint('[roots] élagage des extractions: $e');
    } finally {
      _pruningArchives = false;
    }
  }

  /// Le chemin natif d'une entrée.
  String absolutePathOf(LinkedEntry e) {
    final r = byId(e.rootId);
    if (r == null) return e.relPath;
    return joinPortable(r.path, e.relPath);
  }

  /// Parcourt la racine dans un isolate et REMPLACE sa table des noms. Un
  /// parcours à la fois par racine; une racine injoignable n'efface pas ce
  /// qu'on savait d'elle.
  Future<bool> scan(String rootId) {
    final running = _scanJobs[rootId];
    if (running != null) return running;
    if (byId(rootId) == null) return Future.value(false);
    final job = _scan(rootId);
    _scanJobs[rootId] = job;
    return job.whenComplete(() => _scanJobs.remove(rootId));
  }

  Future<bool> _scan(String rootId) async {
    final r = byId(rootId);
    if (r == null || !_scanning.add(rootId)) return false;
    _scannedAt[rootId] = DateTime.now();
    notifyListeners();
    final ops = LocalOps.instance;
    var changed = false;
    try {
      // Un morceau se charge: il passe d'abord, le parcours démarre après.
      await _yieldToUser();
      if (r.kind == LocalRootKind.saf) {
        return changed = await _scanSaf(r);
      }
      if (!await Directory(r.path).exists()) {
        _roots = [for (final x in _roots) x.id == rootId ? x.copyWith(available: false) : x];
        return false;
      }
      ops.begin(LocalOpKind.scan, name: r.label, phase: LocalOpPhase.scanning);
      final port = ReceivePort();
      var seen = 0;
      port.listen((n) {
        seen = n as int;
        ops.progress(seen);
      });
      // ⚠️ Le jeu d'extensions se calcule ICI, sur l'isolate principal, et
      // VOYAGE en argument: c'est une globale dérivée de `kEngines`, et
      // engines.dart tire le plugin FFI — l'initialiser dans l'isolate de
      // parcours levait là-bas, le parcours « réussissait » avec zéro entrée
      // et l'écran restait vide sans un mot (mesuré sur macOS le 2026-10-27).
      final exts = Set<String>.of(_kIndexedExts);
      final skip = r.id == appFolderId ? _appFolderSkip : const <String>{};
      final entries = await _runWalk(r.path, exts, skip, port.sendPort);
      port.close();
      ops.phase(LocalOpPhase.registering, total: entries.length);
      await _yieldToUser();
      changed = await LocalDb.instance.syncLinkedEntries(rootId, entries);
      _emptyDirs.removeWhere((k) => k.startsWith('$rootId|'));
      _roots = [
        for (final x in _roots)
          x.id == rootId ? x.copyWith(available: true, clearScanError: true) : x
      ];
      debugPrint('[roots] ${r.label}: ${entries.length} entrées'
          '${changed ? '' : ' (inchangé)'}');
    } catch (e) {
      debugPrint('[roots] parcours ${r.label}: $e');
      _roots = [
        for (final x in _roots)
          x.id == rootId ? x.copyWith(scanError: '$e') : x
      ];
    } finally {
      ops.end();
      _scanning.remove(rootId);
      notifyListeners();
      // Après la fin de CE travail: `scan` rendrait sinon le parcours en cours.
      if (_again.remove(rootId)) {
        Timer.run(() => refresh(rootId, minGap: Duration.zero));
      }
    }
    return changed;
  }

  /// Android: le parcours est NATIF (une requête `DocumentsContract` par
  /// dossier), hors du fil principal côté Kotlin.
  Future<bool> _scanSaf(LocalRoot r) async {
    final ops = LocalOps.instance;
    var changed = false;
    ops.begin(LocalOpKind.scan, name: r.label, phase: LocalOpPhase.scanning);
    try {
      final ok = await _saf.invokeMethod<bool>('hasPermission', {'uri': r.bookmark});
      if (ok != true) {
        _roots = [for (final x in _roots) x.id == r.id ? x.copyWith(available: false) : x];
        return false;
      }
      final raw = await _saf.invokeListMethod<dynamic>('walk', {
        'uri': r.bookmark,
        'exts': _kIndexedExts.toList(),
      });
      final entries = <LinkedEntry>[
        for (final e in raw ?? const [])
          if (e is Map && e['rel'] is String)
            LinkedEntry('', e['rel'] as String,
                size: (e['size'] as num?)?.toInt(),
                mtimeMs: (e['mtime'] as num?)?.toInt()),
      ];
      ops.phase(LocalOpPhase.registering, total: entries.length);
      await _yieldToUser();
      changed = await LocalDb.instance.syncLinkedEntries(r.id, entries);
      _emptyDirs.removeWhere((k) => k.startsWith('${r.id}|'));
      _roots = [
        for (final x in _roots)
          x.id == r.id ? x.copyWith(available: true, clearScanError: true) : x
      ];
      debugPrint('[roots] ${r.label}: ${entries.length} entrées (SAF)'
          '${changed ? '' : ' (inchangé)'}');
    } catch (e) {
      debugPrint('[roots] parcours SAF ${r.label}: $e');
      _roots = [
        for (final x in _roots) x.id == r.id ? x.copyWith(scanError: '$e') : x
      ];
    } finally {
      ops.end();
    }
    return changed;
  }

  /// Un chemin d'une racine SAF JOIGNABLE est « présent » même s'il n'est pas
  /// (encore) dans le cache: il le sera à la lecture. Sans ça la bibliothèque
  /// grisait comme « sur un autre appareil » tout fichier pas encore joué.
  bool isVirtuallyPresent(String absolute) {
    final r = rootOf(absolute);
    return r != null && r.kind == LocalRootKind.saf && r.available;
  }

  /// Le moteur peut-il ouvrir [absolute] ? Vrai s'il est sur le disque, ou
  /// si c'est un fichier d'une racine SAF joignable que le moteur lit EN
  /// PLACE (mode direct): il n'a alors jamais d'existence dans le cache, et
  /// les gardes « le fichier est-il là ? » des chemins de lecture le
  /// jetaient avant le moteur.
  Future<bool> existsHere(String absolute) async =>
      await File(absolute).exists() || readInPlace(absolute);

  bool existsHereSync(String absolute) =>
      File(absolute).existsSync() || readInPlace(absolute);

  bool readInPlace(String absolute) => _direct && isVirtuallyPresent(absolute);

  /// ⚠️ Dans SA méthode, exprès: une fermeture capture le CONTEXTE de la
  /// fonction qui la contient, partagé avec les autres fermetures de cette
  /// fonction. Écrite dans [scan], à côté du `port.listen` qui touche
  /// `LocalOps`, elle emportait l'instance et ses écouteurs — l'arbre de
  /// widgets entier — et `Isolate.run` refusait: « object is unsendable ».
  /// Ici le contexte ne contient que trois valeurs envoyables.
  static Future<List<LinkedEntry>> _runWalk(String path, Set<String> exts,
          Set<String> skipTop, SendPort progress, {String start = ''}) =>
      Isolate.run(() => _walk(path, exts, skipTop, progress, start: start));

  /// Le parcours lui-même, hors de l'isolate principal. Pas de liens
  /// symboliques (une boucle serait fatale), pas de dossiers cachés.
  /// [start] ('' ou terminé par '/') borne le parcours à un sous-arbre; les
  /// relatifs rendus restent ceux de la RACINE.
  static List<LinkedEntry> _walk(String root, Set<String> exts,
      Set<String> skipTop, SendPort progress, {String start = ''}) {
    final out = <LinkedEntry>[];
    var seen = 0;
    void visit(Directory d, {required bool top}) {
      List<FileSystemEntity> children;
      try {
        children = d.listSync(followLinks: false);
      } catch (_) {
        return; // un dossier illisible n'arrête pas le parcours
      }
      for (final e in children) {
        var name = p.basename(e.path);
        if (e is Directory) {
          if (name.startsWith('.')) continue;
          if (top && skipTop.contains(name.toLowerCase())) continue;
          visit(e, top: false);
        } else if (e is File) {
          // Un fichier iCloud pas encore descendu n'existe que sous la forme
          // `.nom.icloud`: on l'indexe sous son VRAI nom — la lecture le fera
          // descendre (LocalRoots.materialize).
          var rel = portableRelative(e.path, from: root);
          final placeholder = icloudPlaceholderName(name);
          if (placeholder != null) {
            name = placeholder;
            final slash = rel.lastIndexOf('/');
            rel = '${slash < 0 ? '' : rel.substring(0, slash + 1)}$name';
          } else if (name.startsWith('.')) {
            continue;
          }
          if (!isIndexedFileName(name, exts: exts)) continue;
          FileStat? st;
          if (placeholder == null) {
            try { st = e.statSync(); } catch (_) {}
          }
          out.add(LinkedEntry('', rel,
              size: st?.size, mtimeMs: st?.modified.millisecondsSinceEpoch));
        }
        if (++seen % 500 == 0) progress.send(seen);
      }
    }
    visit(Directory(start.isEmpty ? root : joinPortable(root, start)),
        top: start.isEmpty);
    return out;
  }

  /// Rend jouables des chemins de dossiers liés: un fichier iCloud encore à
  /// l'état d'espace réservé est descendu d'abord (iOS). Rend les chemins qui
  /// existent, dans l'ordre; un fichier qui n'a pas pu venir est écarté (la
  /// file avance sans lui).
  ///
  /// Android: le lot copié est MINIMAL par défaut — le fichier et ses
  /// compagnons évidents ([minimalStagingSetFor]); ce qui manquerait encore
  /// est rattrapé après le chargement ([stageMissed]). [generous] copie le
  /// dossier comme avant ([stagingSetFor]): pour ce qui se prépare EN FOND
  /// (le morceau suivant, armé pour le gapless), où personne n'attend et où
  /// aucun rechargement ne pourra rattraper un compagnon manquant.
  Future<List<String>> materialize(List<String> paths,
      {bool generous = false}) async {
    if (!Platform.isAndroid && !Platform.isIOS) return paths;
    _staging++; // un parcours en cours cède: l'utilisateur attend ce fichier
    try {
      return Platform.isAndroid
          ? await _stageSaf(paths, generous: generous)
          : await _downloadPlaceholders(paths);
    } finally {
      _staging--;
    }
  }

  Future<List<String>> _downloadPlaceholders(List<String> paths) async {
    final out = <String>[];
    for (final path in paths) {
      if (await File(path).exists()) {
        out.add(path);
        continue;
      }
      final dir = p.dirname(path);
      final ph = p.join(dir, '.${p.basename(path)}.icloud');
      if (!await File(ph).exists()) continue;
      try {
        final ok = await _channel.invokeMethod<bool>('download', {'path': path});
        if (ok == true) out.add(path);
      } catch (e) {
        debugPrint('[roots] descente iCloud $path: $e');
      }
    }
    return out;
  }

  /// Android: met en scène dans le cache les fichiers de [paths] qui viennent
  /// d'une racine SAF et n'y sont pas encore — avec leurs VOISINS, car le
  /// moteur va chercher ses compagnons par nom dans le dossier du fichier
  /// (samples Amiga, `_lib` PSF, `.pdx`, M3U…). Les autres chemins passent.
  Future<List<String>> _stageSaf(List<String> paths,
      {bool generous = false}) async {
    final out = <String>[];
    final staged = <String>{};
    // Un dossier se met en scène UNE fois par appel, même pour cent fichiers.
    final doneDirs = <String>{};
    for (final path in paths) {
      final hit = relPathOf(path);
      if (hit == null || hit.$1.kind != LocalRootKind.saf) {
        out.add(path);
        continue;
      }
      final (root, rel) = hit;
      final slash = rel.lastIndexOf('/');
      final relDir = slash < 0 ? '' : rel.substring(0, slash);
      if (_direct) {
        _publishVfs();
        await _stageForDart(root, rel, relDir);
        out.add(path);
        continue;
      }
      final dirKey = '${root.id}|$relDir';
      // Le lot minimal dépend du FICHIER: seul le lot généreux vaut pour tout
      // le dossier et se fait une fois par appel.
      if (!generous || !doneDirs.contains(dirKey) || !await File(path).exists()) {
        if (!generous && await File(path).exists()) {
          try { await File(path).setLastModified(DateTime.now()); } catch (_) {}
          out.add(path);
          continue; // déjà en cache: ses compagnons y sont venus avec lui
        }
        doneDirs.add(dirKey);
        try {
          final list = await _saf.invokeListMethod<dynamic>(
              'listDir', {'uri': root.bookmark, 'rel': relDir});
          final siblings = <SafSibling>[
            for (final e in list ?? const [])
              if (e is Map && e['name'] is String)
                SafSibling(e['name'] as String,
                    size: (e['size'] as num?)?.toInt() ?? 0,
                    isDir: e['dir'] == true),
          ];
          final file = rel.substring(slash + 1);
          final names = generous
              ? stagingSetFor(file, siblings,
                  wholeDirBytes: kStageWholeDirBytes)
              : minimalStagingSetFor(file, siblings);
          final rels = [
            for (final n in names) relDir.isEmpty ? n : '$relDir/$n',
          ];
          final copied = await _saf.invokeListMethod<dynamic>('copy', {
            'uri': root.bookmark,
            'rels': rels,
            'dest': root.path,
          });
          for (final c in copied ?? const []) {
            if (c is String) staged.add(joinPortable(root.path, c));
          }
        } catch (e) {
          debugPrint('[roots] mise en scène $rel: $e');
        }
      }
      if (await File(path).exists()) {
        // Touché: le plus récemment JOUÉ est le dernier à partir (LRU).
        try { await File(path).setLastModified(DateTime.now()); } catch (_) {}
        out.add(path);
      }
    }
    if (staged.isNotEmpty) unawaited(_pruneSafCache(keep: {...out, ...staged}));
    return out;
  }

  /// Mode direct: le moteur lit le dossier en place, mais DART lit lui-même
  /// quelques fichiers — les M3U voisins (sous-chansons, titres). Seuls
  /// ceux-là sont copiés. Une ARCHIVE ne l'est plus: l'extracteur natif
  /// l'ouvre par `fopen`, que la couche interceptée sert en place
  /// (rewamp_extract.c, `open_reader`).
  Future<void> _stageForDart(LocalRoot root, String rel, String relDir) async {
    final file = rel.substring(rel.lastIndexOf('/') + 1);
    final lower = file.toLowerCase();
    try {
      final list = await _saf.invokeListMethod<dynamic>(
          'listDir', {'uri': root.bookmark, 'rel': relDir});
      final siblings = <SafSibling>[
        for (final e in list ?? const [])
          if (e is Map && e['name'] is String)
            SafSibling(e['name'] as String,
                size: (e['size'] as num?)?.toInt() ?? 0,
                isDir: e['dir'] == true),
      ];
      final names = <String>{
        if (lower.endsWith('.m3u') || lower.endsWith('.m3u8')) file,
        for (final n in minimalStagingSetFor(file, siblings))
          if (n.toLowerCase().endsWith('.m3u') ||
              n.toLowerCase().endsWith('.m3u8')) n,
      };
      final want = [
        for (final n in names)
          if (!File(joinPortable(root.path, relDir.isEmpty ? n : '$relDir/$n'))
              .existsSync())
            relDir.isEmpty ? n : '$relDir/$n',
      ];
      if (want.isEmpty) return;
      await _saf.invokeListMethod<dynamic>('copy', {
        'uri': root.bookmark,
        'rels': want,
        'dest': root.path,
      });
    } catch (e) {
      debugPrint('[roots] lecture directe $rel: $e');
    }
  }

  /// Dossiers où le filet généreux a déjà servi (session): pas deux fois.
  final _generousDirs = <String>{};

  /// Après un chargement: [missed] = les chemins que le moteur a demandés
  /// sans les trouver (`RewampAudio.missedFiles`). Pour un fichier d'une
  /// racine SAF, copie ceux que le dossier d'origine possède et rend VRAI —
  /// l'appelant recharge alors le morceau. Faux = rien à faire de plus.
  ///
  /// Un nom demandé qui n'existe PAS tel quel n'est pas forcément une
  /// fausse piste: UADE cherche ensuite un voisin par préfixe ou par casse
  /// DANS le dossier, qu'un dossier partiel ne peut pas lui offrir. D'où le
  /// filet: quand rien ne correspond, le dossier est mis en scène à
  /// l'ancienne (entier s'il est petit), une fois par dossier et par session.
  Future<bool> stageMissed(String mainPath, List<String> missed) async {
    if (!Platform.isAndroid || missed.isEmpty) return false;
    final hit = relPathOf(mainPath);
    if (hit == null || hit.$1.kind != LocalRootKind.saf) return false;
    final (root, rel) = hit;
    final slash = rel.lastIndexOf('/');
    final relDir = slash < 0 ? '' : rel.substring(0, slash);
    final dirAbs = p.dirname(mainPath);
    // Seulement ce que le moteur cherchait DANS le dossier du morceau.
    final names = <String>{
      for (final m in missed)
        if (p.equals(p.dirname(m), dirAbs)) p.basename(m),
    };
    if (names.isEmpty) return false;
    _staging++;
    try {
      final list = await _saf.invokeListMethod<dynamic>(
          'listDir', {'uri': root.bookmark, 'rel': relDir});
      final siblings = <SafSibling>[
        for (final e in list ?? const [])
          if (e is Map && e['name'] is String)
            SafSibling(e['name'] as String,
                size: (e['size'] as num?)?.toInt() ?? 0,
                isDir: e['dir'] == true),
      ];
      var want = [
        for (final n in missedStagingMatches(names, siblings))
          if (!File(p.join(dirAbs, n)).existsSync()) n,
      ];
      final dirKey = '${root.id}|$relDir';
      if (want.isEmpty) {
        if (!_generousDirs.add(dirKey)) return false;
        want = [
          for (final n in stagingSetFor(p.basename(mainPath), siblings,
              wholeDirBytes: kStageWholeDirBytes))
            if (!File(p.join(dirAbs, n)).existsSync()) n,
        ];
        if (want.isEmpty) return false;
      }
      final copied = await _saf.invokeListMethod<dynamic>('copy', {
        'uri': root.bookmark,
        'rels': [for (final n in want) relDir.isEmpty ? n : '$relDir/$n'],
        'dest': root.path,
      });
      final got = [
        for (final c in copied ?? const [])
          if (c is String) joinPortable(root.path, c),
      ];
      debugPrint('[roots] compagnons de ${p.basename(mainPath)}: '
          '${got.length}/${want.length} copiés');
      if (got.isEmpty) return false;
      unawaited(_pruneSafCache(keep: {mainPath, ...got}));
      return true;
    } catch (e) {
      debugPrint('[roots] compagnons de $rel: $e');
      return false;
    } finally {
      _staging--;
    }
  }

  /// Le cache de mise en scène reste sous [kSafCacheBytes]: les fichiers les
  /// moins récemment joués partent d'abord, jamais ceux qu'on vient de poser.
  Future<void> _pruneSafCache({required Set<String> keep}) async {
    try {
      final base = Directory(
          p.join((await getApplicationCacheDirectory()).path, 'roots'));
      if (!await base.exists()) return;
      final files = <(File, int, DateTime)>[];
      var total = 0;
      await for (final e in base.list(recursive: true, followLinks: false)) {
        if (e is! File) continue;
        final st = await e.stat();
        files.add((e, st.size, st.modified));
        total += st.size;
      }
      if (total <= kSafCacheBytes) return;
      files.sort((a, b) => a.$3.compareTo(b.$3));
      for (final (f, size, _) in files) {
        if (total <= kSafCacheBytes) break;
        if (keep.contains(f.path)) continue;
        try {
          await f.delete();
          total -= size;
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('[roots] élagage du cache: $e');
    }
  }

  static String _newId() {
    final r = DateTime.now().microsecondsSinceEpoch;
    return 'root-${r.toRadixString(36)}';
  }

  @visibleForTesting
  void debugSetRoots(List<LocalRoot> roots) {
    _roots = roots;
    _shortcuts = const [];
    _loaded = true;
    notifyListeners();
  }
}
