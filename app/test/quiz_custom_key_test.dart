import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/quiz_core.dart';
import 'package:rewamp/quiz_screen.dart';

void main() {
  test('la clé d\'un quiz sur mesure se relit à l\'identique', () {
    final c = QuizCriteria.fromParams({
      's': 'games,micro8',
      'pf': 'Mega Drive|Super Nintendo',
      'ar': '0b1f8a8e-1c2d-4e5f-8a9b-0c1d2e3f4a5b~Yuzo Koshiro',
      'g': 'Razor 1911',
      'y0': '1988',
      'pod': '1',
      'k': 'album,title',
      'n': '5',
      'mb': '25',
    });
    final h = quizCustomKey('abc123', c);
    expect(h, startsWith('custom/abc123?'));
    final back = quizParseKey(h)!;
    expect(back.seed, 'abc123');
    expect(back.c.toParams(), c.toParams());
    expect(back.c.artists.single.name, 'Yuzo Koshiro');
    expect(back.c.platforms, ['Mega Drive', 'Super Nintendo']);
  });

  test('critères vides: pas de « ? », et une clé étrangère est refusée', () {
    expect(quizCustomKey('xyz', QuizCriteria()), 'custom/xyz');
    expect(quizParseKey('custom/xyz')!.c.toParams(), '');
    expect(quizParseKey('games/2026-11-01'), isNull);
    expect(quizParseKey('custom/AB'), isNull);
  });
}
