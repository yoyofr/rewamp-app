import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/rewamp_db.dart';

void main() {
  test('get_remix_info: original composer text, albums, exact songs, productions', () {
    final r = RemixInfo.fromJson({
      'collection': 'rko',
      'original': {
        'title': 'Bazooka Bill',
        'composer': 'Neil Brennan',
        'albums': [
          {'album_id': 'a1', 'name': 'Bazooka Bill', 'platform': 'C64'},
          {'name': 'no id'},
        ],
        'songs': [
          {'song_id': 's1', 'title': 'Bazooka Bill', 'collection': 'hvsc', 'subsong_index': 1},
          {'title': 'no id'},
        ],
        'productions': [
          {'id': 1234, 'title': 'Some Demo', 'demozoo_url': 'https://demozoo.org/productions/1234/'},
        ],
      },
    });
    expect(r.composer, 'Neil Brennan');
    expect(r.games.single.albums.single.albumId, 'a1');
    expect(r.songs.single.subsongIndex, 1);
    expect(r.songs.single.collection, 'hvsc');
    expect(r.productions.single.id, 1234);
  });

  test('a record with no original says nothing', () {
    final r = RemixInfo.fromJson({'collection': 'amigaremix', 'original': null});
    expect(r.composer, isNull);
    expect(r.games, isEmpty);
    expect(r.songs, isEmpty);
    expect(r.productions, isEmpty);
  });

  test('remix-composer is an original-work credit, not an author', () {
    const a = Artist(id: 'x', name: 'Allister Brimble', source: 'remix-composer');
    expect(a.isOriginalWork, isTrue);
  });
}
