// A radio of local files takes ONE track per source: a multi-subsong module
// or an archive must not fill the queue with all its entries.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/local_db.dart' show TrackRecord;
import 'package:rewamp/local_open.dart';

TrackRecord _t(String path, int sub, {double? secs}) => TrackRecord(
      id: '',
      filePath: path,
      entryPath: '',
      subsongIdx: sub,
      title: '$path#$sub',
      durationS: secs,
      source: 'local',
      isFavorite: false,
      inLibrary: false,
      playCount: 0,
    );

void main() {
  test('one track per source, sources in first-seen order', () {
    final tracks = [
      for (var i = 0; i < 20; i++) _t('/m/a.sid', i),
      _t('/m/b.mod', 0),
      for (var i = 0; i < 5; i++) _t('/m/c.nsf', i),
    ];
    for (var seed = 0; seed < 50; seed++) {
      final out = pickOnePerSource(tracks,
          sourceKey: (t) => t.filePath, random: Random(seed));
      expect([for (final t in out) t.filePath],
          ['/m/a.sid', '/m/b.mod', '/m/c.nsf']);
    }
  });

  test('the pick varies', () {
    final tracks = [for (var i = 0; i < 20; i++) _t('/m/a.sid', i)];
    final seen = {
      for (var seed = 0; seed < 50; seed++)
        pickOnePerSource(tracks,
                sourceKey: (t) => t.filePath, random: Random(seed))
            .single
            .subsongIdx,
    };
    expect(seen.length, greaterThan(5));
  });

  test('members of one archive count as one source', () {
    final tracks = [
      _t('/cache/x.zip!/01.spc', 0),
      _t('/cache/x.zip!/02.spc', 0),
      _t('/cache/y.zip!/01.spc', 0),
    ];
    final out = pickOnePerSource(tracks,
        sourceKey: (t) => t.filePath.split('!').first, random: Random(1));
    expect(out.length, 2);
  });

  test('a too-short entry is drawn only when nothing else is left', () {
    final tracks = [
      _t('/m/a.gbs', 0, secs: 1),
      _t('/m/a.gbs', 1, secs: 90),
      _t('/m/a.gbs', 2, secs: 2),
      _t('/m/b.gbs', 0, secs: 1),
      _t('/m/c.gbs', 0), // unknown length passes
    ];
    for (var seed = 0; seed < 30; seed++) {
      final out = pickOnePerSource(tracks,
          sourceKey: (t) => t.filePath, minMs: 5000, random: Random(seed));
      expect(out[0].subsongIdx, 1);
      expect(out[1].filePath, '/m/b.gbs');
      expect(out[2].filePath, '/m/c.gbs');
    }
  });
}
