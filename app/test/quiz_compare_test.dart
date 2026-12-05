// The comparison chart's data, shared rules with webapp/quizcompare.js:
// one value per day per player, a day not played breaks the line except in
// the cumulative view, the time axis is ordered oldest first.
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/quiz_compare_screen.dart';

Map<String, Object?> s(int total, int correct, int points) =>
    {'games': 1, 'total': total, 'correct': correct, 'points': points};

void main() {
  final byDay = <Map>[
    {'key': '2026-12-03', 'me': s(10, 8, 720), 'them': s(10, 9, 850)},
    {'key': '2026-12-01', 'me': null, 'them': s(20, 15, 1300)},
    {'key': '2026-11-28', 'me': s(10, 6, 500), 'them': null},
  ];

  test('points per day: oldest first, a day not played is a gap', () {
    final r = quizCmpSeries(byDay, QuizCmpMetric.points);
    expect(r.days, ['2026-11-28', '2026-12-01', '2026-12-03']);
    expect(r.me, [500, null, 720]);
    expect(r.them, [null, 1300, 850]);
  });

  test('correct answers in percent', () {
    final r = quizCmpSeries(byDay, QuizCmpMetric.accuracy);
    expect(r.me, [60, null, 80]);
    expect(r.them, [null, 75, 90]);
  });

  test('cumulative points carry over the days not played', () {
    final r = quizCmpSeries(byDay, QuizCmpMetric.cumul);
    expect(r.me, [500, 500, 1220]);
    expect(r.them, [0, 1300, 2150]);
  });

  test('round axis maximum', () {
    expect([0, 7, 130, 2450, 3620].map(quizCmpNiceMax), [1, 10, 200, 2500, 5000]);
  });

  test('who leads', () {
    expect(quizCmpWinner(3, 2), 1);
    expect(quizCmpWinner(2, 3), -1);
    expect(quizCmpWinner(6.2, 7.9, lowerIsBetter: true), 1);
    expect(quizCmpWinner(null, 3), 0);
    expect(quizCmpWinner(4, 4), 0);
  });

  test('no question, no percentage', () {
    expect(quizCmpPct(null), isNull);
    expect(quizCmpPct({'total': 0, 'correct': 0}), isNull);
  });
}
