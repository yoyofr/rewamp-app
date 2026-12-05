// OC ReMix's record and the song links, as the client reads them
// (get_song_context.page_url / extra_urls, get_ocremix_info) — shapes copied
// from the live API on 2026-12-01.
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/local_db.dart' show SidCover, SidSubsongCache;
import 'package:rewamp/rewamp_db.dart';
import 'package:rewamp/song_source_info.dart' show afterNamesForSubsong;

void main() {
  test('extra_urls: order kept, label falls back to the host, junk dropped', () {
    final l = SongLink.listFrom([
      {'url': 'https://www.youtube.com/watch?v=x', 'kind': 'video', 'label': 'YouTube'},
      {'url': 'https://ocremix.org/song/1/a', 'kind': 'reference', 'label': 'Original: Stage 4'},
      {'url': 'http://vgmdb.net/album/41889'},
      {'url': ''},
      'nope',
    ]);
    expect([for (final x in l) x.label], ['YouTube', 'Original: Stage 4', 'vgmdb.net']);
    expect([for (final x in l) x.kind], ['video', 'reference', 'other']);
    expect(SongLink.listFrom(null), isEmpty);
  });

  test('a remix: composers come from its SOURCES, once each', () {
    final i = OcremixInfo.fromJson({
      'kind': 'remix',
      'sources': [
        {'name': 'Stage 4', 'composers': [{'id': 117, 'name': 'Marumo'}, {'id': 13, 'name': 'Naoki Kodaka'}]},
        {'name': 'Stage 1', 'composers': [{'id': 13, 'name': 'Naoki Kodaka'}]},
      ],
      'games': [
        {
          'name': 'Journey to Silius',
          'composers': [{'id': 474, 'name': 'Mabochan'}],
          'albums': [
            {'name': 'Journey to Silius', 'album_id': 'a1', 'platform': 'NES', 'collection': 'jw_nsf'},
            {'name': 'no id'},
          ],
        },
        {'name': 'Unmatched game', 'albums': []},
      ],
    });
    expect(i.composers, ['Marumo', 'Naoki Kodaka']);
    expect(i.games.length, 2);
    expect(i.games.first.albums.single.albumId, 'a1');
    expect(i.games.last.albums, isEmpty);
  });

  test('an album: no sources, so the composers of its games', () {
    final i = OcremixInfo.fromJson({
      'kind': 'album',
      'games': [
        {'name': "Conker's Bad Fur Day", 'composers': [{'name': 'Robin Beanland'}], 'albums': []},
      ],
    });
    expect(i.composers, ['Robin Beanland']);
    expect(i.isRemix, isFalse);
  });

  test('the KIND decides, not the shape: a remix never takes its games\' composers', () {
    final i = OcremixInfo.fromJson({
      'kind': 'remix',
      'sources': [],
      'games': [
        {'name': 'Game', 'composers': [{'name': 'A'}, {'name': 'B'}], 'albums': []},
      ],
    });
    expect(i.isRemix, isTrue);
    expect(i.composers, isEmpty);
  });

  test('an album record: catalogue, date, credits and pages in the server order', () {
    final i = OcremixInfo.fromJson({
      'kind': 'album',
      'catalog': 'OCRA-0029',
      'published': '2011-11-22',
      'album_page_url': 'https://ocremix.org/album/33/x',
      'credits': {
        'Artwork': [{'id': 1, 'name': 'Lisa Coffman'}, {'id': 2, 'name': 'Paul Veer'}],
        'Directors': [{'id': 3, 'name': 'Rekcahdam'}],
        'Empty': [],
      },
      'refs': {
        'Album Record: VGMDb': 'http://vgmdb.net/album/30122',
        'Album: Record - MusicBrainz': 'https://musicbrainz.org/release-group/x',
        'Album: Video - YouTube Trailer': 'https://www.youtube.com/watch?v=x',
        'Album: Personal - Homepage': '',
      },
      'games': [],
    });
    expect(i.catalog, 'OCRA-0029');
    expect(i.published, DateTime(2011, 11, 22));
    expect(i.pageUrl, 'https://ocremix.org/album/33/x');
    expect([for (final c in i.credits) c.role], ['Artwork', 'Directors']);
    expect(i.credits.first.names, ['Lisa Coffman', 'Paul Veer']);
    expect([for (final r in i.refs) r.label], ['VGMDb', 'MusicBrainz', 'YouTube Trailer']);
    expect([for (final r in i.refs) r.kind], ['reference', 'reference', 'video']);
  });

  test('a remix record has none of the album fields', () {
    final i = OcremixInfo.fromJson({'kind': 'remix', 'sources': [], 'games': []});
    expect(i.catalog, isNull);
    expect(i.credits, isEmpty);
    expect(i.refs, isEmpty);
  });

  test('a SID: « after » follows the subsong, not the file', () {
    final stil = [
      const SidSubsongCache(idx: 1),
      const SidSubsongCache(idx: 19, stilCovers: [
        SidCover(title: 'Magnetic Fields, Part 4', artist: 'Jean-Michel Jarre'),
      ]),
    ];
    const file = ['Miki Higashino', 'Jean-Michel Jarre'];
    expect(afterNamesForSubsong(file, stil, 18), ['Jean-Michel Jarre']);
    expect(afterNamesForSubsong(file, stil, 0), ['Miki Higashino']);
    expect(afterNamesForSubsong(file, const [], 0), file);
  });

  test('the context carries page_url, extra_urls and the composer source', () {
    final c = SongContext.fromJson({
      'song_id': '3b093566-f6f7-5141-9e93-1fabfe9ac258',
      'title': '0373',
      'collection': 'ocremix',
      'filename': '0373.mp3',
      'format_ext': 'mp3',
      'download_url': 'https://files.rewamp.app/ocremix/0373.mp3',
      'page_url': 'https://ocremix.org/remix/OCR03897',
      'extra_urls': [{'url': 'https://www.youtube.com/watch?v=x', 'kind': 'video', 'label': 'YouTube'}],
      'artists': [
        {'id': 'a', 'name': 'Sir_NutS', 'source': 'index', 'guessed': false},
        {'id': 'b', 'name': 'Marumo', 'source': 'ocremix-composer', 'guessed': false},
      ],
    });
    expect(c.pageUrl, 'https://ocremix.org/remix/OCR03897');
    expect(c.extraUrls.single.kind, 'video');
    expect([for (final a in c.artists) if (a.source == 'ocremix-composer') a.name], ['Marumo']);
    // The play-ready row credits the remixer alone, ids aligned with names.
    expect(c.song.artistNames, ['Sir_NutS']);
    expect(c.song.artistIds, ['a']);
    expect(const Artist(id: 'x', name: 'n', source: 'stil').isOriginalWork, isTrue);
    expect(const Artist(id: 'x', name: 'n', source: 'gd3').isOriginalWork, isFalse);
    expect(SongContext.fromJson({'song_id': 'x', 'title': 't', 'collection': 'hvsc', 'filename': 'a.sid', 'format_ext': 'sid', 'download_url': 'https://h/a.sid'}).pageUrl, isNull);
  });
}
