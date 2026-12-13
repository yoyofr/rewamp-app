// An archive of a LINKED folder is unpacked into the app cache, at a
// deterministic place that names its root and its archive:
//
//   <cache>/linked_archives/<root id>/<relative>/x.zip!/<member>
//
// A member's path alone must therefore give back the archive to unpack again
// (the cache can be emptied at any time), tell that the entry is still
// reachable, and yield an identity that does not depend on the cache.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rewamp/library_identity.dart';
import 'package:rewamp/local_roots.dart';

LocalRoot _root(String id, String path,
        {LocalRootKind kind = LocalRootKind.folder, bool available = true}) =>
    LocalRoot(
      id: id,
      kind: kind,
      label: id,
      path: path,
      addedAt: DateTime.fromMillisecondsSinceEpoch(0),
      available: available,
    );

void main() {
  final roots = LocalRoots.instance;

  tearDown(() {
    roots.debugSetRoots(const []);
    roots.archivesBase = null;
  });

  for (final (name, c, music, cache) in [
    ('posix', p.posix, '/home/u/Music', '/home/u/.cache/rewamp'),
    ('windows', p.windows, r'C:\Users\u\Music', r'C:\Users\u\Cache'),
  ]) {
    group('paths ($name)', () {
      late String base;
      setUp(() {
        base = c.join(cache, LocalRoots.kLinkedArchivesDir);
        roots.archivesBase = base;
        roots.debugSetRoots([_root('r1', music)]);
      });

      test('an archive under a root unpacks under its root id', () {
        final archive = c.join(music, 'Games', 'Zelda (NDS).zip');
        expect(
          roots.archiveExtractionDir(archive, ctx: c),
          c.join(base, 'r1', 'Games', 'Zelda (NDS).zip!'),
        );
      });

      test('an archive outside every root keeps the old scheme', () {
        expect(
            roots.archiveExtractionDir(c.join(cache, 'opened', 'a.zip'),
                ctx: c),
            isNull);
      });

      test('an archive inside an unpacked archive keeps the old scheme', () {
        final nested = c.join(base, 'r1', 'a.zip!', 'inner.zip');
        expect(roots.archiveExtractionDir(nested, ctx: c), isNull);
      });

      test('a member gives back its root, its archive and its own path', () {
        final member =
            c.join(base, 'r1', 'Games', 'Zelda (NDS).zip!', 'sub', '01.mini2sf');
        final m = roots.archiveMemberOf(member, ctx: c)!;
        expect(m.$1.id, 'r1');
        expect(m.$2, 'Games/Zelda (NDS).zip');
        expect(m.$3, 'sub/01.mini2sf');
        expect(roots.archiveOfMember(member, ctx: c),
            c.join(music, 'Games', 'Zelda (NDS).zip'));
        // The identity the account keeps: portable, relative to the root.
        expect(roots.archiveMemberRel(member, ctx: c),
            'Games/Zelda (NDS).zip!/sub/01.mini2sf');
      });

      test('a FOLDER named like an archive is not the archive', () {
        final member = c.join(base, 'r1', 'rips.zip', 'real.7z!', 'a.spc');
        final m = roots.archiveMemberOf(member, ctx: c)!;
        expect(m.$2, 'rips.zip/real.7z');
        expect(m.$3, 'a.spc');
      });

      test('the extraction folder itself is a member with an empty path', () {
        final dir = c.join(base, 'r1', 'a.zip!');
        expect(roots.archiveMemberOf(dir, ctx: c)!.$3, '');
        expect(roots.archiveMemberRel(dir, ctx: c), isNull);
      });

      test('an unknown root, or a path elsewhere, is not a member', () {
        expect(
            roots.archiveMemberOf(c.join(base, 'gone', 'a.zip!', 'x.mod'),
                ctx: c),
            isNull);
        expect(
            roots.archiveMemberOf(c.join(music, 'a.zip!', 'x.mod'), ctx: c),
            isNull);
        expect(roots.archiveMemberOf(c.join(base, 'r1', 'plain', 'x.mod'),
            ctx: c), isNull);
      });

      test('a member is a durable library identity, not a throwaway', () {
        final member = c.join(base, 'r1', 'a.zip!', 'x.mod');
        expect(
          libraryRefKind(member,
              imports: c.join(cache, 'local'),
              downloads: c.join(cache, 'online'),
              archiveCache: c.join(cache, 'local_archives'),
              linkedRoots: [music],
              ctx: c),
          LibraryRefKind.durableImport,
        );
      });
    });
  }

  group('restorable', () {
    late Directory tmp;
    setUp(() {
      tmp = Directory.systemTemp.createTempSync('linked_arch');
      roots.archivesBase = p.join(tmp.path, 'cache', 'linked_archives');
    });
    tearDown(() => tmp.deleteSync(recursive: true));

    test('folder root: restorable while the archive file is there', () {
      final music = Directory(p.join(tmp.path, 'music'))..createSync();
      roots.debugSetRoots([_root('r1', music.path)]);
      final here = p.join(roots.archivesBase!, 'r1', 'a.zip!', 'x.mod');
      final gone = p.join(roots.archivesBase!, 'r1', 'b.zip!', 'x.mod');
      File(p.join(music.path, 'a.zip')).writeAsBytesSync([1]);
      expect(roots.isRestorableArchiveMember(here), isTrue);
      expect(roots.isRestorableArchiveMember(gone), isFalse);
      // The engine cannot open it as is: it must be unpacked again first.
      expect(roots.isVirtuallyPresent(here), isFalse);
    });

    test('SAF root: restorable while the root is reachable', () {
      roots.debugSetRoots([
        _root('s1', p.join(tmp.path, 'roots', 's1'), kind: LocalRootKind.saf),
        _root('s2', p.join(tmp.path, 'roots', 's2'),
            kind: LocalRootKind.saf, available: false),
      ]);
      expect(
          roots.isRestorableArchiveMember(
              p.join(roots.archivesBase!, 's1', 'a.zip!', 'x.mod')),
          isTrue);
      expect(
          roots.isRestorableArchiveMember(
              p.join(roots.archivesBase!, 's2', 'a.zip!', 'x.mod')),
          isFalse);
    });
  });
}
