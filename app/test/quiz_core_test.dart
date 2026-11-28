// Le portage Dart du blind test (lib/quiz_core.dart) contre le JS
// (webapp/quizcore.js): même graine ⇒ même quiz, mêmes points, même format
// de scores sur le compte. Référence: test/fixtures/quizcore_fixture.json,
// générée par `node webapp/tools/quiz_dart_fixture.mjs` — à relancer après
// toute modification de quizcore.js.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/quiz_core.dart';

void main() {
  final f = jsonDecode(File('test/fixtures/quizcore_fixture.json').readAsStringSync()) as Map<String, dynamic>;
  final pool = [for (final x in f['pool'] as List) Map<String, dynamic>.from(x as Map)];

  test('générateur à graine', () {
    for (final e in f['rng'] as List) {
      final r = quizRng(e[0] as String);
      expect([r(), r(), r(), r()], e[1], reason: 'graine « ${e[0]} »');
    }
  });

  test('repli des diacritiques', () {
    for (final e in f['fold'] as List) {
      expect(quizFold(e[0] as String), e[1]);
    }
  });

  test('mêmes réponses tenues pour égales', () {
    for (final e in f['same'] as List) {
      expect(quizSameAnswer(e[0] as String, e[1] as String, e[2] as String), e[3], reason: '${e[0]}: « ${e[1]} » / « ${e[2]} »');
    }
  });

  test('même tirage que le web', () {
    for (final g in f['games'] as List) {
      final o = g['opts'] as Map;
      final out = quizBuildQuestions(pool, g['seed'] as String,
          rounds: (o['rounds'] as int?) ?? kQuizRounds,
          kinds: (o['kinds'] as List?)?.cast<String>(),
          exclude: (o['exclude'] as List?)?.cast<String>().toSet());
      expect([
        for (final q in out) {'kind': q.kind, 'id': q.item['item_id'], 'answer': q.answer, 'choices': q.choices, 'trackPick': q.trackPick}
      ], g['out'], reason: 'graine « ${g['seed']} »');
    }
  });

  test('départ des extraits et points', () {
    for (final e in f['clip'] as List) {
      expect(quizClipStart(e[0] as num, (e[1] as num).toDouble(), e[2] as int, e[3] == null ? double.infinity : (e[3] as num).toDouble()), e[4],
          reason: '$e');
    }
    for (final e in f['points'] as List) {
      expect(quizPointsFor(e[0] as bool, e[1] as num, e[2] as int), e[3], reason: '$e');
    }
    for (final e in f['maxStart'] as List) {
      final v = quizMaxStartFor(Map<String, dynamic>.from(e[0] as Map));
      expect(v.isInfinite ? null : v, e[1], reason: '$e');
    }
  });

  test('scores du compte: même paquet, même relecture', () {
    final results = {for (final e in (f['results'] as Map).entries) e.key as String: Map<String, dynamic>.from(e.value as Map)};
    expect(quizPackYear(results, 2026), f['packed']);
    expect(quizUnpackYear(f['packed'], 2026), f['unpacked']);
    final st = quizStats(results, '2026-11-20'), js = f['stats'] as Map;
    expect([st.games, st.right, st.asked, st.pct, st.points, st.perfect, st.days, st.available, st.done, st.streak, st.bestStreak],
        [for (final k in ['games', 'right', 'asked', 'pct', 'points', 'perfect', 'days', 'available', 'done', 'streak', 'bestStreak']) js[k]]);
    expect({for (final e in st.series.entries) e.key: e.value.toJson()}, js['series']);
  });

  test('calendrier', () {
    expect(quizMonthCells('2026-11'), f['month']);
    expect(quizPastDays('2026-10-25'), f['past']);
  });

  test('critères du quiz sur mesure', () {
    for (final e in f['crit'] as List) {
      final c = QuizCriteria.fromParams(Uri.splitQueryString(e[0] as String));
      expect(c.toJson(), e[1], reason: e[0] as String);
      expect(c.toParams(), e[2], reason: e[0] as String);
      final plan = quizCriteriaPlan(c), js = e[3] as Map;
      expect({'base': plan.base, 'albums': plan.albums, 'tooMany': plan.tooMany, 'combos': plan.combos}, js, reason: e[0] as String);
    }
  });
}
