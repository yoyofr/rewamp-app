// A playlist entry that designates ONE track of an archive album.
//
// The catalogue knows such an album as a single song row (the archive), so the
// entry's id says "this album" and only its FILE NAME says which track. An
// entry pulled from the account and not downloaded yet has no path to derive
// that name from: it used to be pushed back without it, and the account then
// held nineteen identical entries for nineteen different tracks.
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/local_db.dart';
import 'package:rewamp/playlist_sync.dart';

void main() {
  const album = '05fa3d70-5477-5551-a898-59e9c59f4516';

  group('push', () {
    test('an entry pulled without a local file keeps its name', () {
      final payload = PlaylistSync.payloadOf(const PlaylistEntry(
        rowId: 1,
        songId: album,
        fileName: 'Botpck10.umx',
        albumId: 'a28eab00-9d53-5cde-883c-1883768fca93',
      ));
      expect(payload, isNotNull);
      expect(payload!.songId, album);
      expect(payload.extRef, isNotNull);
      expect(payload.extRef!.fileName, 'Botpck10.umx');
      expect(payload.extRef!.albumId, 'a28eab00-9d53-5cde-883c-1883768fca93');
    });

    test('the catalogue name wins over the name on disk', () {
      final payload = PlaylistSync.payloadOf(const PlaylistEntry(
        rowId: 1,
        songId: album,
        fileName: 'Botpck10.umx',
        filePath: '/x/online/jw_pc/a28eab00/Botpck10.it',
      ));
      expect(payload!.extRef!.fileName, 'Botpck10.umx');
    });

    test('an entry added on this device sends the name of its file', () {
      final payload = PlaylistSync.payloadOf(const PlaylistEntry(
        rowId: 1,
        songId: '$album#3',
        filePath: '/x/online/jw_pc/a28eab00/Endgame1_Music.umx',
      ));
      expect(payload!.songId, album);
      expect(payload.extRef!.fileName, 'Endgame1_Music.umx');
      expect(payload.extRef!.subsongIdx, 3, reason: 'the rank, as the web writes it');
    });

    test('the account gets the RANK, not the index the engine plays', () {
      // Absolute KSS numbering: rank 2 of the tracklist plays subsong 9.
      final payload = PlaylistSync.payloadOf(const PlaylistEntry(
        rowId: 1,
        songId: '$album#2',
        subsongIdx: 9,
        fileName: 'ik.kss',
      ));
      expect(payload!.extRef!.subsongIdx, 2);
    });

    test('no rank in the id: the subsong index goes as it is', () {
      final payload = PlaylistSync.payloadOf(const PlaylistEntry(
        rowId: 1,
        songId: album,
        subsongIdx: 18,
        fileName: 'Yie_Ar_Kung_Fu.sid',
      ));
      expect(payload!.extRef!.subsongIdx, 18);
    });

    test('an own file with no catalogue id still travels by its path', () {
      final payload = PlaylistSync.payloadOf(const PlaylistEntry(
        rowId: 1,
        filePath: '/x/local/mine.ogg',
        fileName: 'ignored.ogg',
      ));
      expect(payload!.songId, isNull);
      expect(payload.extRef!.fileName, 'mine.ogg');
    });
  });

  group('matching a pulled row against a local entry', () {
    test('two tracks of one album are two different entries', () {
      expect(PlaylistSync.entryKey(album, 'Botpck10.umx', 0),
          isNot(PlaylistSync.entryKey(album, 'Botmca9.umx', 0)));
    });

    test('the local rank form and the account id are the same entry', () {
      expect(PlaylistSync.entryKey('$album#1', '/a/b/Botpck10.umx', 0),
          PlaylistSync.entryKey(album, 'botpck10.UMX', 0));
    });

    test('a nameless account entry is matched on its id alone', () {
      expect(PlaylistSync.entryKey(album, null, 0, named: false),
          PlaylistSync.entryKey('$album#4', '/a/Botpck10.umx', 0, named: false));
    });
  });

  group('which local file an entry means', () {
    final files = ['/d/Botmca9.umx', '/d/Botpck10.umx', '/d/Endgame1_Music.umx'];

    test('the named file, among the files of one album', () {
      expect(LocalDb.pickPlaylistEntryFile(files, 'botpck10.umx'), 1);
    });

    test('never an arbitrary one when the name matches nothing', () {
      expect(LocalDb.pickPlaylistEntryFile(files, 'gone.umx'), isNull);
    });

    test('same name under another extension, when it is unambiguous', () {
      expect(LocalDb.pickPlaylistEntryFile(files, 'endgame1_music.it'), 2);
      expect(
          LocalDb.pickPlaylistEntryFile(
              ['/d/mdat.a', '/d/mdat.b'], 'mdat.c'),
          isNull);
    });

    test('a single file of the song is taken whatever its name', () {
      expect(LocalDb.pickPlaylistEntryFile(['/d/tune.vgz'], 'tune.vgm'), 0);
      expect(LocalDb.pickPlaylistEntryFile(['/d/renamed.mod'], 'tune.mod'), 0);
    });

    test('a lone file reached only by its rank form is not "the song"', () {
      // One other track of the album happens to be on disk: it is not ours.
      expect(
          LocalDb.pickPlaylistEntryFile(['/d/Botmca9.umx'], 'botpck10.umx',
              exactIds: [false]),
          isNull);
    });

    test('no name: the first file, as before', () {
      expect(LocalDb.pickPlaylistEntryFile(files, null), 0);
    });
  });
}
