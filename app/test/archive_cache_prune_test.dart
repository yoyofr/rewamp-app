// The cache of unpacked linked-folder archives is bounded: past the limit the
// least recently played go first. Nothing is lost — a member unpacks again on
// play — but what is playing must never be pulled from under the engine.
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rewamp/local_roots.dart';

void main() {
  final now = DateTime(2026, 12, 6, 12);
  ArchiveExtraction d(String name, int bytes, int hoursAgo) =>
      ArchiveExtraction(name, bytes, now.subtract(Duration(hours: hoursAgo)));

  test('under the limit: nothing goes', () {
    expect(
        archiveExtractionsToEvict([d('a', 40, 5), d('b', 50, 1)],
            limit: 100, now: now),
        isEmpty);
  });

  test('over the limit: the oldest go, and only as many as needed', () {
    expect(
        archiveExtractionsToEvict(
            [d('new', 50, 1), d('old', 50, 9), d('mid', 50, 5)],
            limit: 100, now: now),
        ['old']);
    expect(
        archiveExtractionsToEvict(
            [d('new', 50, 1), d('old', 50, 9), d('mid', 50, 5)],
            limit: 60, now: now),
        ['old', 'mid']);
  });

  test('kept and just-used folders stay, even over the limit', () {
    final dirs = [
      d('old', 80, 9),
      d('playing', 80, 5),
      ArchiveExtraction('fresh', 80, now.subtract(const Duration(minutes: 2))),
    ];
    expect(
        archiveExtractionsToEvict(dirs,
            limit: 50, now: now, keep: {'playing'}),
        ['old']);
  });

  test('the extraction folder of a member', () {
    final roots = LocalRoots.instance;
    for (final (c, base) in [
      (p.posix, '/c/linked_archives'),
      (p.windows, r'C:\c\linked_archives'),
    ]) {
      roots.archivesBase = base;
      final dir = c.join(base, 'r1', 'Games', 'Zelda.zip!');
      expect(
          roots.extractionDirOfMember(c.join(dir, 'sub', 'a.spc'), ctx: c), dir);
      expect(roots.extractionDirOfMember(dir, ctx: c), dir);
      expect(
          roots.extractionDirOfMember(c.join(base, 'r1', 'x.mod'), ctx: c),
          isNull);
      expect(roots.extractionDirOfMember(c.join(c.dirname(base), 'x'), ctx: c),
          isNull);
    }
    roots.archivesBase = null;
  });
}
