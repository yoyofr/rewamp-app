// Une tracklist serveur d'UNE entrée sans numéro de sous-chanson, pour un
// format conteneur, ne fait que NOMMER le fichier dans l'archive (Ikari (MSX),
// jw_msx: `tracks=[{file: "Ikari (MSX)(1987)(SNK).kss"}]`). La prendre pour
// une liste jouait la sous-chanson 0, VIDE; c'est la sonde qui doit déplier.
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/rewamp_db.dart';

SearchResult _row(String ext, List<AlbumSubsong> subs) => SearchResult(
      songId: 'uuid',
      collection: 'jw_msx',
      title: 'Ikari (MSX)',
      filename: 'Ikari (MSX).$ext',
      album: 'Ikari (MSX)',
      formatExt: ext,
      downloadUrl: null,
      fileSize: 0,
      year: 1987,
      artistNames: const [],
      totalCount: 1,
      subsongs: subs,
    );

void main() {
  test('une entrée sans numéro, format conteneur = le fichier', () {
    final r = _row('kss',
        const [AlbumSubsong(file: 'Ikari (MSX)(1987)(SNK).kss', title: 'x')]);
    expect(RewampDb.isFileOnlyTracklist(r), isTrue);
    expect(RewampDb.hasServerTracklist(r), isFalse);
    expect(RewampDb.expandsFromServerTracklist(r), isFalse);
  });

  test('une entrée NUMÉROTÉE reste une tracklist (zxart: une ligne par tune)', () {
    final r = _row('kss', const [AlbumSubsong(file: 'a.kss', subsong: 6)]);
    expect(RewampDb.isFileOnlyTracklist(r), isFalse);
    expect(RewampDb.expandsFromServerTracklist(r), isTrue);
  });

  test('une entrée sans numéro d\'un format simple reste une tracklist', () {
    final r = _row('psf', const [AlbumSubsong(file: 'a.minipsf')]);
    expect(RewampDb.isFileOnlyTracklist(r), isFalse);
    expect(RewampDb.hasServerTracklist(r), isTrue);
  });

  test('deux entrées = une liste', () {
    final r = _row('kss', const [
      AlbumSubsong(file: 'a.kss'),
      AlbumSubsong(file: 'b.kss'),
    ]);
    expect(RewampDb.isFileOnlyTracklist(r), isFalse);
  });
}
