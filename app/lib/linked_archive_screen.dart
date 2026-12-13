// Une archive d'un dossier lié, ouverte COMME UN DOSSIER: ses pistes sont
// listées sans l'extraire (rewamp_archive_list lit les en-têtes), et en
// toucher une déplie l'archive puis joue à partir d'elle.
//
// Rien n'est indexé: la liste se relit à chaque ouverture, comme un niveau de
// dossier. Les compagnons (bibliothèques PSF, banques) n'y figurent pas — ce
// sont les mêmes règles que l'extraction. Un moteur qui ne sait pas lister
// (plus ancien) ou une archive illisible retombe sur l'ancien geste: lire
// l'archive entière.
import 'dart:math' show Random;

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import 'l10n.dart';
import 'local_open.dart'
    show globalOpenLocalArchiveAt, globalOpenLocalPaths, isArchiveCompanion;
import 'local_ops.dart' show LocalOpsBanner;
import 'local_roots.dart';
import 'play_start.dart';
import 'radio_surprise_buttons.dart';
import 'rewamp_db.dart' show RewampDb;
import 'scrolling_text.dart';

class LinkedArchiveScreen extends StatefulWidget {
  /// Chemin natif de l'archive, sous une racine liée.
  final String archivePath;
  const LinkedArchiveScreen({super.key, required this.archivePath});

  @override
  State<LinkedArchiveScreen> createState() => _LinkedArchiveScreenState();
}

class _LinkedArchiveScreenState extends State<LinkedArchiveScreen> {
  List<(String, int?)>? _files;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<(String, int?)>? files;
    try {
      // iOS: une archive iCloud pas encore descendue l'est ici. Android: lue
      // en place par l'extracteur natif, rien n'est copié.
      await LocalRoots.instance.materialize([widget.archivePath]);
      files = await RewampDb.listLocalArchive(widget.archivePath,
          isCompanion: isArchiveCompanion);
    } catch (_) {}
    if (!mounted) return;
    if (files == null) {
      // Pas de liste: l'ancien geste, lire l'archive entière.
      Navigator.of(context).pop();
      globalOpenLocalPaths?.call([widget.archivePath]);
      return;
    }
    setState(() {
      _files = files;
      _loading = false;
    });
  }

  void _playAll() => globalOpenLocalPaths?.call([widget.archivePath]);

  void _playAt(String rel) =>
      globalOpenLocalArchiveAt?.call(widget.archivePath, rel);

  static String _size(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final files = _files ?? const <(String, int?)>[];
    return Scaffold(
      appBar: AppBar(title: ScrollingText(text: p.basename(widget.archivePath))),
      body: Column(
        children: [
          const LocalOpsBanner(),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _loading ? '' : l10n.albumTrackCount(files.length),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                RadioSurpriseButtons(
                  onPlayAll: files.isEmpty ? null : _playAll,
                  onRadio: null,
                  onSurprise: files.isEmpty
                      ? null
                      : () => _playAt(files[Random().nextInt(files.length)].$1),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : files.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(l10n.homeArchiveEmpty,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: cs.onSurfaceVariant)),
                        ),
                      )
                    : ListView.builder(
                        itemCount: files.length,
                        itemBuilder: (ctx, i) {
                          final (rel, size) = files[i];
                          final slash = rel.lastIndexOf('/');
                          final name =
                              slash < 0 ? rel : rel.substring(slash + 1);
                          final dir = slash < 0 ? '' : rel.substring(0, slash);
                          final sub = [
                            if (dir.isNotEmpty) dir,
                            if (size != null) _size(size),
                          ].join(' · ');
                          return PlayChoiceHold.tile(ListTile(
                            leading: Icon(Icons.music_note_outlined,
                                color: cs.onSurfaceVariant),
                            title: ScrollingText(text: name),
                            subtitle: sub.isEmpty
                                ? null
                                : Text(sub,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                            onTap: () => _playAt(rel),
                          ));
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
