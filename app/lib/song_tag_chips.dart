// Puces de TAGS d'un morceau / album (get_song_context.tags, catégorie → noms),
// le même langage que la feuille d'options d'un morceau: une icône par
// catégorie, un tap = la recherche de ce tag DANS sa catégorie (mig 159), et
// un groupe ouvre l'écran du GROUPE (seul à lister ses productions).
import 'package:flutter/material.dart';

import 'track_options_sheet.dart' show globalOnNavigateTag, globalOnOpenGroup;

IconData tagIconOf(String category) => switch (category) {
      'chip'            => Icons.memory,
      'group'           => Icons.groups,
      'party'           => Icons.celebration,
      'year'            => Icons.calendar_today,
      'production-type' => Icons.category_outlined,
      'platform'        => Icons.devices_other,
      'origin'          => Icons.public,
      // Mêmes glyphes que les cartes de catégorie de Parcourir
      // (search_screen._categoryCardStyle) — un seul langage visuel.
      'arcade-board'    => Icons.developer_board,
      'publisher'       => Icons.storefront_outlined,
      'developer'       => Icons.code,
      'game-genre'      => Icons.sports_esports_outlined,
      'music-genre'     => Icons.queue_music,
      _                 => Icons.sell_outlined,
    };

/// Une puce par tag; rien si [tags] est vide. [skip] = catégories déjà
/// montrées ailleurs sur l'écran (la plateforme l'est toujours).
class SongTagChips extends StatelessWidget {
  final Map<String, List<String>> tags;
  final Set<String> skip;
  /// Tap sur un tag hors groupe; par défaut la recherche de l'onglet
  /// (`globalOnNavigateTag`).
  final void Function(String name, String category)? onTag;
  const SongTagChips(
      {super.key, required this.tags, this.skip = const {}, this.onTag});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final entries = [
      for (final e in tags.entries)
        if (e.key != 'platform' && !skip.contains(e.key))
          for (final name in e.value) (e.key, name),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final (cat, name) in entries)
          ActionChip(
            avatar: Icon(tagIconOf(cat), size: 14),
            label: Text(name),
            labelStyle: tt.bodySmall,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            onPressed: () {
              final group = cat == 'group' ? globalOnOpenGroup : null;
              if (group != null) {
                group(name);
              } else if (onTag != null) {
                onTag!(name, cat);
              } else {
                globalOnNavigateTag?.call(name, category: cat);
              }
            },
          ),
      ],
    );
  }
}
