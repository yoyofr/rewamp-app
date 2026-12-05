import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/local_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A play counts once for EACH artist of its credit.
///
/// The ranking grouped on the flattened label, so an artist was split across
/// every collaboration: on a real account Zuntata came out as seven rows
/// ("Zuntata", "Zuntata & Hisayoshi Ogura"…) and lost first place to an
/// artist with fewer than half its plays.
void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;

  setUp(() async {
    db = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await db.execute('''CREATE TABLE tracks (
      id INTEGER PRIMARY KEY, file_path TEXT, entry_path TEXT,
      subsong_idx INTEGER, title TEXT, artist TEXT, meta_album TEXT,
      album_id TEXT, artwork_url TEXT, format_ext TEXT, duration_s REAL,
      online_id TEXT, ext_key TEXT, platform_name TEXT, year INTEGER)''');
    await db.execute('''CREATE TABLE play_events (
      id INTEGER PRIMARY KEY, track_id INTEGER, played_at INTEGER,
      played_ms INTEGER, backend TEXT)''');
    await db.execute('''CREATE TABLE account_play_events (
      song_id TEXT, subsong_idx INTEGER, ext_key TEXT, played_at INTEGER,
      played_ms INTEGER, backend TEXT, client TEXT)''');
    await db.execute('''CREATE TABLE account_track_meta (
      song_id TEXT, subsong_idx INTEGER, ext_key TEXT, title TEXT,
      album TEXT, album_id TEXT, artwork_url TEXT, artist TEXT,
      collection TEXT, format_ext TEXT, duration_s REAL, platform TEXT,
      year INTEGER, podium INTEGER, groups TEXT)''');
    await db.execute('''CREATE TABLE account_track_artists (
      song_id TEXT, subsong_idx INTEGER, pos INTEGER, name TEXT)''');
  });

  tearDown(() => db.close());

  var at = 1000;
  Future<void> song(String id, String label, List<String>? artists,
      {int plays = 1}) async {
    await db.insert('account_track_meta', {
      'song_id': id, 'subsong_idx': 0, 'ext_key': '', 'title': id,
      'artist': label,
    });
    for (var i = 0; i < (artists?.length ?? 0); i++) {
      await db.insert('account_track_artists',
          {'song_id': id, 'subsong_idx': 0, 'pos': i, 'name': artists![i]});
    }
    for (var i = 0; i < plays; i++) {
      await db.insert('account_play_events', {
        'song_id': id, 'subsong_idx': 0, 'ext_key': '', 'played_at': at++,
        'played_ms': 30000,
      });
    }
  }

  Future<Map<String, (int, int)>> top() async => {
        for (final r in await db
            .rawQuery(LocalDb.statsTopArtistsSql(true, '1=1'), [50]))
          r['k'] as String: (r['plays'] as int, r['track_count'] as int),
      };

  test('a shared credit counts for each of its artists', () async {
    await song('a', 'Zuntata', ['Zuntata'], plays: 2);
    await song('b', 'Zuntata & Hisayoshi Ogura',
        ['Zuntata', 'Hisayoshi Ogura'], plays: 3);
    await song('c', 'Robert Prince', ['Robert Prince'], plays: 4);

    final t = await top();
    expect(t['Zuntata'], (5, 2));
    expect(t['Hisayoshi Ogura'], (3, 1));
    expect(t['Robert Prince'], (4, 1));
    expect(t.keys.first, 'Zuntata');
    expect(t.containsKey('Zuntata & Hisayoshi Ogura'), isFalse);
  });

  test('without the list, the label stands for one artist', () async {
    // A name holding an ampersand is never split from its label.
    await song('a', 'Simon & Garfunkel', null, plays: 2);
    await song('b', '', null);

    final t = await top();
    expect(t, {'Simon & Garfunkel': (2, 1)});
  });
}
