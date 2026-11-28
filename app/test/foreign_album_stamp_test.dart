// Mig locale 82: une ligne rangée sous `online/<collection>/<uuid>/` appartient
// à l'album <uuid>, quoi qu'une matérialisation de liste MÊLÉE ait écrit.
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/local_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _ikari = 'fa583a4e-1a60-56ae-ba07-79b44e363f94';
const _dk = '4c37ab0e-11bb-5dbd-a94c-24dbc50abf28';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('une ligne étrangère retrouve l\'album de son dossier', () async {
    final db = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await db.execute('CREATE TABLE tracks (id TEXT, file_path TEXT, '
        'album_id TEXT, meta_album TEXT, source TEXT, play_count INTEGER, '
        'is_favorite INTEGER, in_library INTEGER)');
    await db.execute(
        'CREATE TABLE album_materialised (album_id TEXT, track_count INTEGER)');
    Future<void> row(String id, String path, String? album, String? name) =>
        db.insert('tracks', {
          'id': id, 'file_path': path, 'album_id': album, 'meta_album': name,
          'source': 'online', 'play_count': 1, 'is_favorite': 0, 'in_library': 0,
        });
    await row('a', '/d/online/jw_msx/$_ikari/Ikari.kss', _ikari, 'Ikari (MSX)');
    await row('b', '/d/online/jw_usf/$_dk/Donkey Kong 64.usf', _ikari, 'Ikari (MSX)');
    await row('c', '/d/online/modland/Artiste/amiga/Album/x.mod', _ikari, 'Ikari (MSX)');
    await db.insert('album_materialised', {'album_id': _ikari, 'track_count': 3});

    expect(await LocalDb.repairForeignAlbumStamps(db), 1);
    final r = {
      for (final x in await db.query('tracks')) x['id']: x,
    };
    expect(r['a']!['album_id'], _ikari);
    expect(r['a']!['meta_album'], 'Ikari (MSX)');
    expect(r['b']!['album_id'], _dk);
    expect(r['b']!['meta_album'], isNull);
    // Ancien rangement par artiste: aucun uuid à lire, on ne devine pas.
    expect(r['c']!['album_id'], _ikari);
    expect(await db.query('album_materialised'), isEmpty);
    await db.close();
  });

  // Constat sur une COPIE d'une vraie base, quand elle est fournie.
  test('copie de base réelle', () async {
    final path = Platform.environment['REWAMP_DB_COPY'];
    if (path == null) return;
    final db = await databaseFactory.openDatabase(path);
    final n = await LocalDb.repairForeignAlbumStamps(db);
    final left = await db.rawQuery(
        "SELECT COUNT(*) c FROM tracks WHERE album_id = '$_ikari'");
    // ignore: avoid_print
    print('réparées: $n, lignes Ikari: ${left.first['c']}');
    await db.close();
  });
}
