import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/list_station.dart';

void main() {
  group('DeckStation', () {
    test('a batch is small, never the whole list', () async {
      final s = DeckStation<int, int>(
          List.generate(100, (i) => i), (i) async => [i],
          rand: Random(1));
      final first = await s.next();
      expect(first.length, kDeckBatch);
    });

    test('every entry once per round, then a new round', () async {
      final s = DeckStation<int, int>(
          List.generate(10, (i) => i), (i) async => [i],
          batch: 5, rand: Random(2));
      final round1 = [...await s.next(), ...await s.next()];
      expect(round1.toSet(), {for (var i = 0; i < 10; i++) i});
      final round2 = [...await s.next(), ...await s.next()];
      expect(round2.toSet(), round1.toSet());
    });

    test('one entity deals all its rows without repeat, then loops',
        () async {
      var fetches = 0;
      final s = DeckStation<String, int>(['album'], (_) async {
        fetches++;
        return List.generate(6, (i) => i);
      }, batch: 3, rand: Random(3));
      final a = [...await s.next(), ...await s.next()];
      expect(a.toSet().length, 6);
      expect((await s.next()).length, 3);
      expect(fetches, 1, reason: 'an entity is expanded once');
    });

    test('entities are interleaved, one row each per round', () async {
      final s = DeckStation<int, String>(
          [0, 1], (e) async => ['$e-a', '$e-b', '$e-c'],
          batch: 2, rand: Random(4));
      final b = await s.next();
      expect(b.map((x) => x[0]).toSet(), {'0', '1'});
    });

    test('dead entities are dropped; all dead gives an empty batch',
        () async {
      final s = DeckStation<int, int>([0, 1, 2], (e) async {
        if (e == 1) throw Exception('offline');
        return e == 2 ? <int>[] : [e];
      }, batch: 3, rand: Random(5));
      expect((await s.next()).toSet(), {0});
      final none = DeckStation<int, int>([0], (_) async => <int>[]);
      expect(await none.next(), isEmpty);
    });
  });
}
