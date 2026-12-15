// Une playlist DÉSIGNÉE (touchée dans le navigateur local, déposée seule) est
// ouverte et dépliée; dans un lot mêlé, ou au parcours d'un dossier, elle
// reste écartée — sinon les M3U d'un rip mettraient chaque sous-chanson
// plusieurs fois en file. Avant, un M3U seul finissait en « Rien de jouable ».
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/local_open.dart';

void main() {
  bool noDir(String _) => false;
  const dir = '/rips/Balloon Kid';

  test('a playlist designated alone is kept', () {
    expect(keptOpenPaths(['$dir/DMG-BT-USA.m3u'], isDirectory: noDir),
        ['$dir/DMG-BT-USA.m3u']);
    expect(keptOpenPaths(['$dir/a.M3U8'], isDirectory: noDir), ['$dir/a.M3U8']);
  });

  test('several playlists designated together are all kept', () {
    final paths = ['$dir/01 Main Theme.m3u', '$dir/02 Intro.m3u'];
    expect(keptOpenPaths(paths, isDirectory: noDir), paths);
  });

  test('in a mixed lot the files play and the playlists step aside', () {
    expect(
        keptOpenPaths(['$dir/DMG-BT-USA.m3u', '$dir/DMG-BT-USA.gbs'],
            isDirectory: noDir),
        ['$dir/DMG-BT-USA.gbs']);
  });

  test('a playlist next to things that are not music is not rescued', () {
    expect(
        keptOpenPaths(['$dir/DMG-BT-USA.m3u', '$dir/cover.jpg'],
            isDirectory: noDir),
        isEmpty);
  });

  test('a folder is always kept, its content is judged later', () {
    expect(
        keptOpenPaths([dir, '$dir/x.m3u'], isDirectory: (p) => p == dir),
        [dir]);
  });
}
