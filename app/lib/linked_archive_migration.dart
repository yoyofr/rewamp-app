// Une archive d'un dossier LIÉ se dépliait dans `<cache>/local_archives/
// <radical>_<taille>/`, comme une archive simplement ouverte. Ce chemin ne
// disait pas d'où elle venait: le cache vidé (Android le fait quand la place
// manque), ses pistes restaient « absentes » pour de bon dans la file, les
// récents et les playlists.
//
// Elle se déplie désormais sous `<cache>/linked_archives/<racine>/<relatif>/
// x.zip!/` (voir LocalRoots.archiveMemberOf), d'où l'on sait la re-déplier.
// Ce fichier amène ce qui existait avant vers ce schéma, une fois:
//
//   - une extraction encore SUR LE DISQUE nomme son archive dans `.source`:
//     le dossier est déplacé, les chemins stockés suivent;
//   - une extraction DISPARUE n'a laissé que des chemins en base. Le nom du
//     dossier donne le radical et la taille de l'archive: si UNE SEULE entrée
//     des dossiers liés y correspond, les chemins sont réécrits vers son
//     nouveau dossier — vide pour l'instant, re-déplié à la première lecture.
//     Deux candidates: on ne devine pas.
//
// Les cinq porteurs de chemin suivent: les quatre de la base
// (LocalDb.rewriteLocalPaths) et la file persistée.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'library_identity.dart' show LibraryRoots;
import 'library_presence.dart' show invalidateLocalPresence;
import 'local_db.dart';
import 'local_roots.dart';
import 'rewamp_db.dart' show RewampDb;
import 'storage_roots.dart' show rewriteQueueFilePaths;

const _kStamp = 'linked_archives_migrated';

/// Le dossier `<base>/<clé>` d'où vient [path], ou null s'il n'est pas sous
/// [oldBase]. Pur.
@visibleForTesting
String? oldExtractionDirOf(String path, String oldBase, {p.Context? ctx}) {
  final c = ctx ?? p.context;
  if (!c.isWithin(oldBase, path)) return null;
  final first = c.split(c.relative(path, from: oldBase)).first;
  return c.join(oldBase, first);
}

/// `(radical assaini, taille)` lus dans le nom d'un ancien dossier
/// d'extraction, `<radical>_<taille>`. Null si le nom n'a pas cette forme. Pur.
@visibleForTesting
(String, int)? parseOldExtractionKey(String dirName) {
  final i = dirName.lastIndexOf('_');
  if (i <= 0) return null;
  final size = int.tryParse(dirName.substring(i + 1));
  if (size == null) return null;
  return (dirName.substring(0, i), size);
}

/// Parmi [candidates] (entrées liées de la bonne TAILLE), celle dont le nom
/// d'archive reproduit [dirName] — ou null s'il n'y en a aucune, ou plusieurs.
/// Pur.
@visibleForTesting
LinkedEntry? uniqueArchiveFor(String dirName, List<LinkedEntry> candidates) {
  LinkedEntry? hit;
  for (final e in candidates) {
    final ext = p.posix.extension(e.name).replaceFirst('.', '').toLowerCase();
    if (!RewampDb.kLocalArchiveExts.contains(ext)) continue;
    final size = e.size;
    if (size == null) continue;
    if (RewampDb.localArchiveCacheKey(e.name, size) != dirName) continue;
    if (hit != null) return null; // ambigu
    hit = e;
  }
  return hit;
}

/// À appeler une fois au lancement, APRÈS `LocalRoots.instance.init()` et
/// avant que la file ne soit restaurée. Sans effet dès la deuxième fois.
Future<void> migrateLinkedArchiveExtractions() async {
  final roots = LocalRoots.instance;
  final oldBase = LibraryRoots.archiveCache;
  if (oldBase == null || roots.archivesBase == null) return;
  final File stamp;
  try {
    stamp = File(p.join((await getApplicationSupportDirectory()).path, _kStamp));
    if (await stamp.exists()) return;
  } catch (_) {
    return;
  }
  // Aucune racine: rien à migrer, et rien ne pourra l'être plus tard non plus
  // (une archive liée demain se dépliera directement au nouvel endroit).
  if (roots.roots.isNotEmpty) {
    try {
      await _migrate(roots, oldBase);
    } catch (e) {
      debugPrint('[archives] migration: $e');
      return; // pas d'estampille: nouvelle tentative au prochain lancement
    }
  }
  try {
    await stamp.create(recursive: true);
  } catch (_) {}
}

Future<void> _migrate(LocalRoots roots, String oldBase) async {
  final moves = <String, String>{}; // ancien dossier → nouveau dossier

  // 1. Extractions encore sur le disque: `.source` nomme l'archive.
  final base = Directory(oldBase);
  if (await base.exists()) {
    await for (final e in base.list(followLinks: false)) {
      if (e is! Directory) continue;
      try {
        final src = File(p.join(e.path, '.source'));
        if (!await src.exists()) continue;
        final dest = roots.archiveExtractionDir((await src.readAsString()).trim());
        if (dest == null) continue;
        final key = parseOldExtractionKey(p.basename(e.path));
        if (await Directory(dest).exists()) {
          // Déjà dépliée au nouvel endroit: l'ancienne copie est en trop.
          await e.delete(recursive: true);
        } else {
          await Directory(p.dirname(dest)).create(recursive: true);
          await e.rename(dest);
          // Le marqueur du nouveau schéma porte la TAILLE de l'archive.
          final marker = File(p.join(dest, '.extracted'));
          if (key != null && await marker.exists()) {
            await marker.writeAsString('${key.$2}', flush: true);
          }
        }
        moves[e.path] = dest;
      } catch (err) {
        debugPrint('[archives] ${e.path}: $err');
      }
    }
  }

  // 2. Extractions disparues: seuls des chemins en base en témoignent.
  final stored = await LocalDb.instance
      .storedPathsContaining('${p.separator}local_archives${p.separator}');
  final orphanDirs = <String>{
    for (final f in stored)
      if (oldExtractionDirOf(f, oldBase) case final d?)
        if (!moves.containsKey(d) && !Directory(d).existsSync()) d,
  };
  for (final d in orphanDirs) {
    final name = p.basename(d);
    final key = parseOldExtractionKey(name);
    if (key == null) continue;
    final entry = uniqueArchiveFor(
        name, await LocalDb.instance.linkedEntriesOfSize(key.$2));
    if (entry == null) continue;
    final dest = roots.archiveExtractionDir(roots.absolutePathOf(entry));
    if (dest != null) moves[d] = dest;
  }

  for (final m in moves.entries) {
    // Fusion plutôt que simple réécriture: si le nouveau dossier a déjà ses
    // lignes, celles de l'ancien les rejoignent (♥, écoutes) sans doublon.
    await LocalDb.instance.supersedeArchiveExtraction(m.key, m.value);
    await rewriteQueueFilePaths(m.key, m.value);
  }
  if (moves.isNotEmpty) {
    invalidateLocalPresence();
    debugPrint('[archives] ${moves.length} extraction(s) migrée(s)');
  }
}
