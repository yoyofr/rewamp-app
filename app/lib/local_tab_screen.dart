// La racine de l'onglet « Local »: deux arbres, et les deux gestes qui font
// entrer des fichiers dans l'app.
//
// Pourquoi un niveau de plus plutôt que deux onglets: ce sont deux arbres du
// MÊME contenu — ce que cet appareil possède — et ils se parcourent de la même
// façon (mêmes dossiers, même recherche, même « tout lire »). Ce qui les
// sépare est la PROPRIÉTÉ: les imports appartiennent à l'utilisateur (il les
// supprime d'ici), les téléchargements appartiennent au catalogue (ils se
// re-téléchargent, et leur suppression est un geste de place disque, dans
// Réglages → Données → Stockage).

import 'dart:io' show Directory, Platform;

import 'package:flutter/material.dart';

import 'l10n.dart';
import 'local_db.dart';
import 'local_ops.dart' show LocalOpsBanner;
import 'local_import.dart' show showLocalImportSheet;
import 'local_library_screen.dart';
import 'folder_picker.dart' show withPickedFolder;
import 'linked_root_screen.dart';
import 'local_roots.dart';
import 'picker_memory.dart' show PickerSlot;

class LocalTabScreen extends StatefulWidget {
  /// « Lire des fichiers » / « Lire un dossier » — les sélecteurs d'OUVERTURE
  /// (écoute jetable), pas l'import. Fournis par la coquille, qui seule sait
  /// mettre en file. Le bouton unique de la barre ouvre une feuille de choix,
  /// symétrique du « + » (importer des fichiers / un dossier).
  final Future<void> Function(BuildContext context)? onPlayFiles;
  final Future<void> Function(BuildContext context)? onPlayFolder;

  const LocalTabScreen({super.key, this.onPlayFiles, this.onPlayFolder});

  @override
  State<LocalTabScreen> createState() => _LocalTabScreenState();
}

class _LocalTabScreenState extends State<LocalTabScreen> {
  int? _imports;
  int? _downloads;
  /// Compte de la table des noms, par racine liée (null = pas encore lu).
  Map<String, int> _linkedCounts = const {};
  Map<LocalShortcut, (int, bool)> _shortcuts = const {};

  @override
  void initState() {
    super.initState();
    _load();
    // Un import, une suppression ou un téléchargement changent les comptes.
    LocalDb.instance.addListener(_load);
    // Lier, délier, finir un parcours: la liste des dossiers liés bouge.
    LocalRoots.instance.addListener(_load);
  }

  @override
  void dispose() {
    LocalDb.instance.removeListener(_load);
    LocalRoots.instance.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    // Des COMPTES, pas des listes: cet écran n'affiche que deux nombres, et il
    // se recharge à chaque notification de la base. Charger les deux listes
    // entières coûtait un balayage complet de `tracks` (voir
    // LocalDb.countDownloadedTracks).
    final imports   = await LocalDb.instance.countLocalImports();
    final downloads = await LocalDb.instance.countDownloadedTracks();
    final linked = <String, int>{
      for (final r in LocalRoots.instance.roots)
        r.id: await LocalDb.instance.countLinkedEntries(r.id),
    };
    // Raccourcis: le compte de LEUR sous-arbre, et si le dossier est là
    // (une racine SAF n'a pas de dossier sur disque: la racine fait foi).
    final roots = LocalRoots.instance;
    final cuts = <LocalShortcut, (int, bool)>{};
    for (final s in roots.shortcuts) {
      final root = roots.byId(s.rootId);
      final path = roots.shortcutPath(s);
      final here = root != null &&
          root.available &&
          (root.kind == LocalRootKind.saf ||
              (path != null && await Directory(path).exists()));
      cuts[s] = (
        await LocalDb.instance.countLinkedEntriesUnder(s.rootId, s.relDir),
        here,
      );
    }
    if (!mounted) return;
    setState(() {
      _imports = imports;
      _downloads = downloads;
      _linkedCounts = linked;
      _shortcuts = cuts;
    });
  }

  /// Fichiers ou dossier — la même paire que le « + », côté lecture.
  Future<void> _showPlaySheet() async {
    final l10n = context.l10n;
    final choice = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.onPlayFiles != null)
              ListTile(
                leading: const Icon(Icons.audio_file_outlined),
                title: Text(l10n.homePlayFiles),
                onTap: () => Navigator.pop(ctx, 0),
              ),
            if (widget.onPlayFolder != null)
              ListTile(
                leading: const Icon(Icons.folder_open),
                title: Text(l10n.homePlayFolder),
                onTap: () => Navigator.pop(ctx, 1),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 0) {
      await widget.onPlayFiles!(context);
    } else {
      await widget.onPlayFolder!(context);
    }
  }

  void _open(LocalBrowseSource source, String title) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => LocalLibraryScreen(source: source, title: title),
      ));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navLocal),
      ),
      // `ListView` (un `BoxScrollView`) lit la marge basse du chrome TOUT SEUL
      // tant qu'on ne lui donne pas de `padding` — voir shell_insets.dart.
      body: ListView(
        children: [
          // Un import ou une suppression en cours se voit ICI d'abord — c'est
          // l'écran où l'on revient voir si c'est fini.
          const LocalOpsBanner(),
          // Les ACTIONS d'abord, et dans la LISTE — pas en haut à droite.
          // Reléguées en icônes d'AppBar elles étaient les deux gestes les
          // plus utiles de l'écran et les moins visibles: deux glyphes sans
          // texte, à l'opposé du regard qui descend la liste. Un écran qui
          // n'offre que deux rubriques a la place de les montrer en toutes
          // lettres.
          //
          // ⚠️ Libellés au VERBE: « Lecture » était un NOM et détonnait à côté
          // d'« Importer ». Une ligne de liste qui déclenche une action se lit
          // à l'infinitif — et elle annonce les DEUX choix de la feuille
          // qu'elle ouvre (fichier ou dossier), sinon on ne sait pas avant
          // d'avoir tapé.
          if (widget.onPlayFiles != null || widget.onPlayFolder != null)
            _entry(
              cs,
              icon: Icons.audio_file_outlined,
              label: l10n.localActionPlay,
              count: null,
              subtitle: '',
              onTap: _showPlaySheet,
            ),
          _entry(
            cs,
            icon: Icons.library_add_outlined,
            label: l10n.localActionImport,
            count: null,
            subtitle: '',
            onTap: () => showLocalImportSheet(context),
          ),
          const Divider(height: 1),
          _entry(
            cs,
            icon: Icons.download_outlined,
            label: l10n.downloadsTitle,
            count: _downloads,
            onTap: () =>
                _open(LocalBrowseSource.downloads, l10n.downloadsTitle),
          ),
          _entry(
            cs,
            icon: Icons.folder_special_outlined,
            label: l10n.storageLocalImports,
            count: _imports,
            onTap: () =>
                _open(LocalBrowseSource.imports, l10n.storageLocalImports),
          ),
          // Dossiers LIÉS (bureau): lus là où ils sont, voir local_roots.dart.
          if (LocalRoots.supported) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
              child: Text(l10n.linkedRootsSection,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: cs.onSurfaceVariant)),
            ),
            for (final r in LocalRoots.instance.roots)
              ListTile(
                leading: Icon(
                    r.available ? Icons.folder_open : Icons.link_off,
                    color: r.available ? cs.primary : cs.outline),
                title: Text(LocalRoots.instance.isAppFolder(r.id)
                    ? l10n.linkedRootAppFolder
                    : r.label),
                subtitle: Text(
                  (LocalRoots.instance.isAppFolder(r.id) &&
                          (_linkedCounts[r.id] ?? 0) == 0 &&
                          !LocalRoots.instance.isScanning(r.id))
                      ? l10n.linkedRootAppFolderHint
                      : !r.available
                      ? l10n.linkedRootUnavailable
                      : r.scanError != null
                          ? r.scanError!
                      : LocalRoots.instance.isScanning(r.id)
                          ? l10n.localOpsScanning(r.label)
                          : l10n.linkedRootsSubtitle(_linkedCounts[r.id] ?? 0),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => LinkedRootScreen(rootId: r.id),
                )),
              ),
            // Raccourcis vers un sous-dossier d'une racine (LocalShortcut):
            // même écran que la racine, ouvert sur ce dossier.
            for (final s in LocalRoots.instance.shortcuts)
              ListTile(
                leading: Icon(
                    (_shortcuts[s]?.$2 ?? true)
                        ? Icons.drive_file_move_outline
                        : Icons.link_off,
                    color: (_shortcuts[s]?.$2 ?? true)
                        ? cs.primary
                        : cs.outline),
                title: Text(s.label),
                subtitle: Text(
                  (_shortcuts[s]?.$2 ?? true)
                      ? l10n.linkedRootsSubtitle(_shortcuts[s]?.$1 ?? 0)
                      : l10n.linkedRootUnavailable,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (_) => LocalRoots.instance.removeShortcut(s),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                        value: 'unlink', child: Text(l10n.linkedRootUnlink)),
                  ],
                ),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) =>
                      LinkedRootScreen(rootId: s.rootId, relDir: s.relDir),
                )),
              ),
            ListTile(
              leading: Icon(Icons.add_link, color: cs.primary),
              title: Text(l10n.linkedRootsLink),
              subtitle: Text(l10n.linkedRootsLinkSubtitle),
              onTap: _linkFolder,
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _linkFolder() async {
    // Android: le sélecteur d'ARBRE du système (permission persistée), pas un
    // chemin — voir LocalRoots.linkSaf.
    if (Platform.isAndroid) {
      await LocalRoots.instance.linkSaf();
      return;
    }
    await withPickedFolder<void>(
      (path) => LocalRoots.instance.link(path),
      slot: PickerSlot.music,
    );
  }

  /// Une ligne de l'écran. [subtitle] vide = pas de sous-titre du tout: une
  /// ACTION n'a pas de compte à afficher, et lui coller « … » lui ferait
  /// promettre un chargement qui ne viendra jamais.
  Widget _entry(
    ColorScheme cs, {
    required IconData icon,
    required String label,
    required int? count,
    required VoidCallback onTap,
    String? subtitle,
  }) {
    final l10n = context.l10n;
    return ListTile(
      leading: Icon(icon, color: cs.primary),
      title: Text(label),
      // Le compte est CHARGÉ, pas deviné: un arbre vide et un arbre pas encore
      // lu ne se disent pas pareil.
      subtitle: subtitle != null
          ? (subtitle.isEmpty ? null : Text(subtitle))
          : Text(count == null ? '…' : l10n.albumTrackCount(count)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
