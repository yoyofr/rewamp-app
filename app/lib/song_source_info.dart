// What a catalogue song's SOURCE SITE says about it, in the player's info
// panel (server: `get_song_context.page_url` / `extra_urls`, valid for every
// collection, `get_ocremix_info` for OC ReMix, `get_remix_info` for the
// community remix sites AmigaRemix and RKO).
//
// Rules from the server contract:
//  - every link here OPENS IN THE BROWSER; an in-app video comes from the
//    usual `videos` list, the YouTube entry of `extra_urls` is only a link;
//  - an OC ReMix's authors are its REMIXERS. The composer of the original game
//    music is shown as « after … », never as a co-author;
//  - a game with albums of our catalogue offers its original soundtrack;
//  - an ALBUM has a record of its own (catalogue number, credits, pages
//    elsewhere), shown under its track list.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'l10n.dart';
import 'local_db.dart' show LocalDb, SidSubsongCache;
import 'player_controller.dart';
import 'production_screen.dart' show globalOnOpenProduction;
import 'rewamp_db.dart'
    show OcremixGame, OcremixInfo, RemixInfo, RewampDb, SongLink;
import 'track_options_sheet.dart'
    show
        PlayChoice,
        globalOnNavigateAlbum,
        globalOnNavigateArtist,
        globalOnPlayNowSong,
        globalOnQueueAdd,
        showPlayChoiceSheet;

Future<void> _open(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {/* nothing to open with: the label stays */}
}

IconData _iconOf(SongLink l) => switch (l.kind) {
      'video' => Icons.smart_display_outlined,
      'reference' => Icons.menu_book_outlined,
      _ => Icons.link,
    };

/// The context credits a FILE; a SID's subsongs can cover different works (one
/// tune of a game rip after Jean-Michel Jarre, the others after the arcade
/// composer). With the file's STIL entries: the covers of THIS subsong when it
/// has some, otherwise the file's credits minus those STIL pins on another
/// subsong. [subsongIdx] is 0-based, [SidSubsongCache.idx] 1-based.
List<String> afterNamesForSubsong(
    List<String> fileWide, List<SidSubsongCache> stil, int subsongIdx) {
  List<String> covered(SidSubsongCache s) => [
        if (s.stilCovers.isNotEmpty)
          for (final c in s.stilCovers)
            if ((c.artist ?? '').isNotEmpty) c.artist!
        else if ((s.stilArtist ?? '').isNotEmpty)
          s.stilArtist!,
      ];
  final own = <String>{
    for (final s in stil)
      if (s.idx - 1 == subsongIdx) ...covered(s)
  };
  if (own.isNotEmpty) return own.toList();
  final elsewhere = {
    for (final s in stil)
      for (final n in covered(s)) n.toLowerCase()
  };
  return [
    for (final n in fileWide)
      if (!elsewhere.contains(n.toLowerCase())) n
  ];
}

final _linkStyle = TextButton.styleFrom(
  padding: const EdgeInsets.symmetric(horizontal: 6),
  visualDensity: VisualDensity.compact,
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
);

/// « View on the source site » then the secondary pages, in the order given.
Widget _linkRow(AppLocalizations l10n, String? page, List<SongLink> links) =>
    Wrap(
      spacing: 2,
      children: [
        if (page != null)
          Tooltip(
            message: page,
            child: TextButton.icon(
              style: _linkStyle,
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(l10n.songViewOnSite),
              onPressed: () => _open(page),
            ),
          ),
        for (final l in links)
          Tooltip(
            message: l.url,
            child: TextButton.icon(
              style: _linkStyle,
              icon: Icon(_iconOf(l), size: 16),
              label: Text(l.label),
              onPressed: () => _open(l.url),
            ),
          ),
      ],
    );

/// One chip per album of our catalogue that is the original soundtrack of one
/// of [games]. [beforeNavigating] closes whatever sits above the browser.
Widget _soundtrackChips(List<OcremixGame> games, {VoidCallback? beforeNavigating}) =>
    Wrap(
      spacing: 6,
      runSpacing: -4,
      children: [
        for (final g in games)
          for (final a in g.albums)
            ActionChip(
              avatar: const Icon(Icons.album_outlined, size: 14),
              label: Text((a.platform ?? '').isEmpty
                  ? a.name
                  : '${a.name} · ${a.platform}'),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onPressed: () {
                final go = globalOnNavigateAlbum;
                if (go == null) return;
                beforeNavigating?.call();
                go(a.name,
                    collection: a.collection,
                    platform: a.platform,
                    artworkUrl: a.artworkUrl,
                    albumId: a.albumId);
              },
            ),
      ],
    );

/// The server's English role key, translated when we know it — an unknown
/// role is shown as the site writes it rather than hidden.
String _roleLabel(AppLocalizations l10n, String role) => switch (role) {
      'Arrangers' => l10n.albumCreditArrangers,
      'Composers' => l10n.albumCreditComposers,
      'Directors' => l10n.albumCreditDirectors,
      'Assistant Directors' => l10n.albumCreditAssistantDirectors,
      'Performers' => l10n.albumCreditPerformers,
      'Artwork' => l10n.albumCreditArtwork,
      'Lyrics' => l10n.albumCreditLyrics,
      'Audio Engineers' => l10n.albumCreditAudioEngineers,
      _ => role,
    };

/// OC ReMix's record of an ALBUM, under its track list: catalogue number and
/// release date, credits by role, the original soundtracks we carry, and the
/// album's pages elsewhere. Renders nothing for any other collection, and
/// nothing until (or unless) the record arrives.
class AlbumSourceInfo extends StatefulWidget {
  final String albumId;
  const AlbumSourceInfo({super.key, required this.albumId});

  @override
  State<AlbumSourceInfo> createState() => _AlbumSourceInfoState();
}

class _AlbumSourceInfoState extends State<AlbumSourceInfo> {
  late Future<OcremixInfo?> _record =
      RewampDb.getOcremixAlbumInfo(widget.albumId);

  @override
  void didUpdateWidget(AlbumSourceInfo old) {
    super.didUpdateWidget(old);
    if (old.albumId != widget.albumId) {
      _record = RewampDb.getOcremixAlbumInfo(widget.albumId);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<OcremixInfo?>(
        future: _record,
        builder: (context, snap) {
          final info = snap.data;
          // A remix record carries none of the album fields.
          if (info == null || info.isRemix) return const SizedBox.shrink();
          final l10n = context.l10n;
          final theme = Theme.of(context);
          final small = theme.textTheme.bodySmall;
          final muted =
              small?.copyWith(color: theme.colorScheme.onSurfaceVariant);
          final head = [
            if (info.catalog != null) info.catalog!,
            if (info.published != null)
              DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
                  .format(info.published!),
          ].join(' · ');
          final hasAlbums = info.games.any((g) => g.albums.isNotEmpty);
          if (head.isEmpty && info.credits.isEmpty && !hasAlbums &&
              info.pageUrl == null && info.refs.isEmpty) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (head.isNotEmpty) ...[
                  Text(head, style: small),
                  const SizedBox(height: 8),
                ],
                for (final c in info.credits) ...[
                  Text(_roleLabel(l10n, c.role), style: muted),
                  // A tribute album credits eighty composers: the first lines
                  // say who, the rest is on the album's page.
                  Text(c.names.join(', '),
                      style: small,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                ],
                if (hasAlbums) ...[
                  Text(l10n.songOriginalSoundtrack, style: muted),
                  const SizedBox(height: 2),
                  _soundtrackChips(info.games),
                  const SizedBox(height: 4),
                ],
                if (info.pageUrl != null || info.refs.isNotEmpty)
                  _linkRow(l10n, info.pageUrl, info.refs),
              ],
            ),
          );
        },
      );
}

/// Plays the EXACT original piece a remix arranges: [subsongIndex] is the
/// real (0-based) subsong — RKO names the very tune of the .sid it remixes.
/// Asks first when it would replace the queue, like every other play tap.
Future<void> _playOriginal(
    BuildContext context, String songId, int subsongIndex) async {
  final row = await RewampDb.getSongEntry(songId, subsongIndex: subsongIndex);
  if (row == null || !context.mounted) return;
  final choice =
      await showPlayChoiceSheet(context, title: row.displayTitle, result: row);
  if (choice == null) return;
  if (choice != PlayChoice.now) {
    await globalOnQueueAdd?.call(row, atEnd: choice == PlayChoice.end);
    return;
  }
  await globalOnPlayNowSong?.call(row);
}

class SongSourceInfo extends StatelessWidget {
  final PlayerController ctrl;

  /// Closes the info sheet AND the player before navigating (the player is an
  /// overlay: a plain pop would pop the screen underneath it).
  final VoidCallback? onLeavePlayer;

  const SongSourceInfo({super.key, required this.ctrl, this.onLeavePlayer});

  @override
  Widget build(BuildContext context) {
    // The song context lands AFTER the track is loaded, often after the sheet
    // opened: follow the controller's state (not its 250 ms position tick).
    return ListenableBuilder(
      listenable: ctrl.stateChanges,
      builder: (context, _) {
        final id = ctrl.currentOnlineId?.split('#').first;
        final ocremix =
            ctrl.songContextCollection == 'ocremix' && id != null && id.isNotEmpty;
        if (ocremix) {
          return FutureBuilder<OcremixInfo?>(
            key: ValueKey(id),
            future: RewampDb.getOcremixInfo(id),
            builder: (context, snap) => _body(context, snap.data, null),
          );
        }
        if (RewampDb.kRemixSiteCollections
                .contains(ctrl.songContextCollection) &&
            id != null && id.isNotEmpty) {
          return FutureBuilder<RemixInfo?>(
            key: ValueKey('remix:$id'),
            future: RewampDb.getRemixInfo(id),
            builder: (context, snap) =>
                _body(context, null, null, remix: snap.data),
          );
        }
        // A SID: its STIL entries say which subsong covers whom.
        final md5 = ctrl.songMd5;
        if (ctrl.songOriginalComposers.isEmpty || md5 == null) {
          return _body(context, null, null);
        }
        return FutureBuilder<List<SidSubsongCache>?>(
          key: ValueKey(md5),
          future: LocalDb.instance.getSidInfoCache(md5),
          builder: (context, snap) => _body(context, null, snap.data),
        );
      },
    );
  }

  /// « After A, B »: each composer the catalogue knows opens his page. The
  /// sentence stays the translated one — the names are spliced in where its
  /// placeholder sits, whatever side of the word that is in a language.
  Widget _afterLine(BuildContext context, List<String> names, TextStyle? style) {
    final go = globalOnNavigateArtist;
    const mark = '\u0001';
    final parts = context.l10n.songAfterComposers(mark).split(mark);
    final link = style?.copyWith(
        decoration: TextDecoration.underline,
        decorationColor: style.color?.withValues(alpha: 0.5));
    return Text.rich(
      TextSpan(style: style, children: [
        TextSpan(text: parts.first),
        for (var i = 0; i < names.length; i++) ...[
          if (i > 0) const TextSpan(text: ', '),
          if (go != null &&
              ctrl.songOriginalComposerIds[names[i].toLowerCase()] != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: InkWell(
                onTap: () {
                  final id =
                      ctrl.songOriginalComposerIds[names[i].toLowerCase()];
                  onLeavePlayer?.call();
                  go(names[i], artistId: id);
                },
                child: Text(names[i], style: link),
              ),
            )
          else
            TextSpan(text: names[i]),
        ],
        if (parts.length > 1) TextSpan(text: parts.last),
      ]),
    );
  }

  Widget _body(BuildContext context, OcremixInfo? info,
      List<SidSubsongCache>? stil, {RemixInfo? remix}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final muted = small?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    // The record names every original composer; the context only lists those
    // who are already artists of the catalogue.
    // ⚠️ Only a REMIX record speaks for this song: an album's record lists
    // the composers of every game the album covers, not of this track.
    // A remix site credits the original composer only when he is already an
    // artist of the catalogue; otherwise its own text says who.
    final after = (info != null && info.isRemix && info.composers.isNotEmpty)
        ? info.composers
        : (remix?.composer != null && ctrl.songOriginalComposers.isEmpty)
            ? [remix!.composer!]
            : stil == null
            ? ctrl.songOriginalComposers
            : afterNamesForSubsong(
                ctrl.songOriginalComposers, stil, ctrl.subsongIdx);
    final page = ctrl.songPageUrl;
    final links = ctrl.songExtraUrls;
    final games = info?.games ?? remix?.games ?? const <OcremixGame>[];
    final hasAlbums = games.any((g) => g.albums.isNotEmpty);
    final originals = remix?.songs ?? const [];
    final productions = remix?.productions ?? const [];
    if (after.isEmpty && page == null && links.isEmpty && !hasAlbums &&
        originals.isEmpty && productions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (after.isNotEmpty) ...[
          _afterLine(context, after, small),
          const SizedBox(height: 4),
        ],
        if (hasAlbums) ...[
          Text(l10n.songOriginalSoundtrack, style: muted),
          const SizedBox(height: 2),
          _soundtrackChips(games, beforeNavigating: onLeavePlayer),
          const SizedBox(height: 4),
        ],
        if (originals.isNotEmpty) ...[
          Text(l10n.songListenOriginal, style: muted),
          const SizedBox(height: 2),
          Wrap(
            spacing: 6,
            runSpacing: -4,
            children: [
              for (final s in originals)
                ActionChip(
                  avatar: const Icon(Icons.play_arrow_rounded, size: 16),
                  label: Text(s.collection == null
                      ? s.title
                      : '${s.title} · ${RewampDb.collectionLabel(s.collection!)}'),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onPressed: () => _playOriginal(context, s.songId, s.subsongIndex),
                ),
            ],
          ),
          const SizedBox(height: 4),
        ],
        if (productions.isNotEmpty) ...[
          Text(l10n.songOriginalProduction, style: muted),
          const SizedBox(height: 2),
          Wrap(
            spacing: 6,
            runSpacing: -4,
            children: [
              for (final p in productions)
                ActionChip(
                  avatar: const Icon(Icons.auto_awesome_outlined, size: 14),
                  label: Text(p.title),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onPressed: () {
                    final go = globalOnOpenProduction;
                    if (go == null) return;
                    onLeavePlayer?.call();
                    go(p.id, title: p.title);
                  },
                ),
            ],
          ),
          const SizedBox(height: 4),
        ],
        if (page != null || links.isNotEmpty) _linkRow(l10n, page, links),
        const SizedBox(height: 8),
      ],
    );
  }
}
