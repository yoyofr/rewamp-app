// "Play all" on a folder of 150 archives used to copy and unpack all 150
// before the first note (rewamp-app#1). Past the first one, an archive now
// enters the queue as ONE entry, unpacked when its turn comes.
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/local_db.dart' show TrackRecord;
import 'package:rewamp/local_open.dart';

void main() {
  group('splitLazyArchives', () {
    test('no archive, or a single one: everything opens now', () {
      expect(splitLazyArchives(['a.mod', 'b.sid']), [
        ['a.mod', 'b.sid']
      ]);
      expect(splitLazyArchives(['a.mod', 'x.zip', 'b.sid']), [
        ['a.mod', 'x.zip', 'b.sid']
      ]);
      expect(splitLazyArchives(const []), [const <String>[]]);
    });

    test('several archives: the first opens, the others wait, order kept', () {
      expect(splitLazyArchives(['x.zip', 'y.7z', 'z.lha']), [
        ['x.zip'],
        'y.7z',
        'z.lha',
      ]);
      expect(
          splitLazyArchives(['a.mod', 'x.zip', 'b.sid', 'y.ZIP', 'c.spc', 'z.rar']),
          [
            ['a.mod', 'x.zip', 'b.sid'],
            'y.ZIP',
            ['c.spc'],
            'z.rar',
          ]);
    });

    test('an .rsn is a track, not an archive to unpack', () {
      expect(splitLazyArchives(['a.rsn', 'b.rsn', 'c.rsn']), [
        ['a.rsn', 'b.rsn', 'c.rsn']
      ]);
    });
  });

  group('the placeholder entry', () {
    test('is recognised by its path alone, and survives a round trip', () {
      final t = deferredArchiveTrack('/music/Games/Zelda (NDS).zip');
      expect(isDeferredArchiveTrack(t), isTrue);
      expect(t.title, 'Zelda (NDS).zip');
      expect(isDeferredArchiveTrack(TrackRecord.fromMap(t.toPersistMap())),
          isTrue);
    });

    test('a track unpacked from an archive is not one', () {
      final t = deferredArchiveTrack('/c/linked_archives/r1/Zelda.zip!/01.mini2sf');
      expect(isDeferredArchiveTrack(t), isFalse);
    });
  });

  test('a library unpacked from an archive is a companion, not a track', () {
    for (final name in ['driver.2sflib', 'GAME.PSFLIB', 'x.usflib', 'kit.sm1']) {
      expect(isArchiveCompanion('/c/a.zip!/$name'), isTrue, reason: name);
    }
    for (final name in ['01.mini2sf', 'a.psf', 'mdat.title', 'b.spc']) {
      expect(isArchiveCompanion('/c/a.zip!/$name'), isFalse, reason: name);
    }
  });
}
