// A radio keeps ONE entry of a multi-subsong file or an album, drawn at
// random, and avoids the entries the "too short" threshold would skip.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/list_station.dart';

void main() {
  int? ms((int, int?) e) => e.$2;

  test('a single entry is returned as is', () {
    expect(pickRadioEntry([(0, 500)], durationMs: ms, minMs: 5000), (0, 500));
  });

  test('the draw is not always the first entry', () {
    final entries = [for (var i = 0; i < 20; i++) (i, 60000)];
    final seen = {
      for (var s = 0; s < 50; s++)
        pickRadioEntry(entries, durationMs: ms, random: Random(s)).$1,
    };
    expect(seen.length, greaterThan(5));
  });

  test('too-short entries are avoided, unknown lengths pass', () {
    final entries = <(int, int?)>[(0, 1000), (1, 90000), (2, 2000), (3, null)];
    for (var s = 0; s < 40; s++) {
      final e = pickRadioEntry(entries,
          durationMs: ms, minMs: 5000, random: Random(s));
      expect(e.$1, anyOf(1, 3));
    }
  });

  test('all too short: one is still drawn', () {
    final entries = <(int, int?)>[(0, 1000), (1, 2000)];
    expect(
        entries,
        contains(pickRadioEntry<(int, int?)>(entries,
            durationMs: ms, minMs: 5000, random: Random(3))));
  });

  test('threshold off (0): everything is eligible', () {
    final entries = <(int, int?)>[(0, 100), (1, 200), (2, 300)];
    final seen = {
      for (var s = 0; s < 40; s++)
        pickRadioEntry(entries, durationMs: ms, random: Random(s)).$1,
    };
    expect(seen, {0, 1, 2});
  });
}
