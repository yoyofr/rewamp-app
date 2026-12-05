import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/live_screen.dart';
import 'package:rewamp/rewamp_db.dart';

LiveFeedRow _r(String id, int sub, String bucket, {int l = 0, int p = 0}) =>
    LiveFeedRow(songId: id, subsongIndex: sub, bucket: bucket, listening: l, plays: p);

String _s(List<LiveFeedRow> rows) => rows
    .map((r) => '${r.songId}/${r.subsongIndex}/${r.bucket}/${r.listening}/${r.plays}')
    .join(' ');

void main() {
  final feed = [
    _r('a', 0, 'now', l: 3),
    _r('b', 2, 'now', l: 1),
    _r('c', 0, 'hour', p: 4),
  ];

  test('nothing announced leaves the feed alone', () {
    expect(identical(withOwnListening(feed, null), feed), isTrue);
    expect(identical(withOwnListening(feed, ''), feed), isTrue);
  });

  test('a tune nobody else plays gets its own row, after equal counts', () {
    expect(_s(withOwnListening(feed, 'z')),
        'a/0/now/3/0 b/2/now/1/0 z/0/now/1/0 c/0/hour/0/4');
  });

  test('a tune others play gains one listener and moves up', () {
    final more = [...feed, _r('d', 0, 'now', l: 1)];
    expect(_s(withOwnListening([more[0], more[3], more[1], more[2]], 'b#2')),
        'a/0/now/3/0 b/2/now/2/0 d/0/now/1/0 c/0/hour/0/4');
  });

  test('the subsong is part of the identity', () {
    expect(_s(withOwnListening(feed, 'b#3')),
        'a/0/now/3/0 b/2/now/1/0 b/3/now/1/0 c/0/hour/0/4');
  });

  test('an empty feed shows the caller alone', () {
    expect(_s(withOwnListening(const [], 'a#1')), 'a/1/now/1/0');
  });
}
