// « Skip duplicates » in the add-to-playlist sheet failed with
// « type 'Null' is not a subtype of type 'String' in type cast » for nearly
// every track of a user with synced playlists: `playlist_tracks.track_id` is
// NULLABLE (an entry pulled from the account has none), and the duplicate
// lookup read the column `as String`.
//
// The test calls the CODE's query against a real SQLite, with the entry shapes
// that exist: linked to a tracks row, and snapshot-only (track_id NULL).
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/local_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  late Database db;

  setUp(() async {
    db = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await db.execute('CREATE TABLE tracks (id TEXT PRIMARY KEY, online_id TEXT, '
        'file_path TEXT, entry_path TEXT, subsong_idx INTEGER)');
    await db.execute('CREATE TABLE playlist_tracks (id INTEGER PRIMARY KEY, '
        'playlist_id TEXT, track_id TEXT, song_id TEXT, file_path TEXT, '
        'entry_path TEXT, subsong_idx INTEGER)');
    await db.insert('tracks', {'id': 't-cat', 'online_id': 'uuid-1', 'file_path': '/a/x.mod', 'subsong_idx': 0});
    await db.insert('tracks', {'id': 't-sub', 'online_id': 'uuid-2', 'file_path': '/a/y.sid', 'subsong_idx': 3});
    await db.insert('tracks', {'id': 't-loc', 'online_id': null, 'file_path': '/imports/z.mod', 'subsong_idx': 0});
    await db.insert('tracks', {'id': 't-new', 'online_id': 'uuid-9', 'file_path': '/a/n.mod', 'subsong_idx': 0});
  });
  tearDown(() => db.close());

  Future<bool> has(String tid) => LocalDb.playlistHasTrackOn(db, 'p1', tid);

  test('a playlist holding snapshot-only entries does not throw', () async {
    await db.insert('playlist_tracks', {'playlist_id': 'p1', 'track_id': null, 'song_id': 'uuid-other', 'subsong_idx': 0});
    expect(await has('t-new'), isFalse);
  });

  test('an entry linked to the tracks row is a duplicate', () async {
    await db.insert('playlist_tracks', {'playlist_id': 'p1', 'track_id': 't-cat'});
    expect(await has('t-cat'), isTrue);
    expect(await has('t-new'), isFalse);
  });

  test('a synced entry (no track_id) matches on song id AND subsong', () async {
    await db.insert('playlist_tracks', {'playlist_id': 'p1', 'track_id': null, 'song_id': 'uuid-1', 'subsong_idx': null});
    await db.insert('playlist_tracks', {'playlist_id': 'p1', 'track_id': null, 'song_id': 'uuid-2', 'subsong_idx': 1});
    expect(await has('t-cat'), isTrue);
    expect(await has('t-sub'), isFalse, reason: 'another subsong of the same file is not a duplicate');
    await db.insert('playlist_tracks', {'playlist_id': 'p1', 'track_id': null, 'song_id': 'uuid-2', 'subsong_idx': 3});
    expect(await has('t-sub'), isTrue);
  });

  test('a local file matches on its path, and only in the same playlist', () async {
    await db.insert('playlist_tracks', {'playlist_id': 'p2', 'track_id': null, 'file_path': '/imports/z.mod'});
    expect(await has('t-loc'), isFalse);
    await db.insert('playlist_tracks', {'playlist_id': 'p1', 'track_id': null, 'file_path': '/imports/z.mod'});
    expect(await has('t-loc'), isTrue);
  });

  // The prompt announces « N already there »; « Skip » then skips. One rule
  // for both, or the dialog lies (or is not shown at all).
  test('the count announced is the number skipped', () async {
    await db.insert('playlist_tracks', {'playlist_id': 'p1', 'track_id': 't-cat'});
    await db.insert('playlist_tracks', {'playlist_id': 'p1', 'track_id': 't-cat'}); // twice: one pair
    await db.insert('playlist_tracks', {'playlist_id': 'p1', 'track_id': null, 'song_id': 'uuid-2', 'subsong_idx': 3});
    await db.insert('playlist_tracks', {'playlist_id': 'p2', 'track_id': null, 'file_path': '/imports/z.mod'});
    await db.insert('playlist_tracks', {'playlist_id': 'p3', 'track_id': 't-new'}); // not asked

    const pids = ['p1', 'p2'], tids = ['t-cat', 't-sub', 't-loc', 't-new'];
    var skipped = 0;
    for (final pid in pids) {
      for (final tid in tids) {
        if (await LocalDb.playlistHasTrackOn(db, pid, tid)) skipped++;
      }
    }
    expect(skipped, 3);
    expect(await LocalDb.countTracksAlreadyInPlaylistsOn(db, pids, tids), skipped);
    expect(await LocalDb.countTracksAlreadyInPlaylistsOn(db, pids, const []), 0);
  });
}
