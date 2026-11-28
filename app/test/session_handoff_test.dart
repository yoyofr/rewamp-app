// « Reprendre sur cet appareil » (session_handoff.dart): le format partagé avec
// le web (webapp/handoff.js), la fusion de la valeur du compte et le choix de
// la session à proposer.
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/session_handoff.dart';

const _a = '11111111-1111-1111-1111-111111111111';
const _b = '22222222-2222-2222-2222-222222222222';

HandoffSession _s(String id, int at, {int cur = 0}) => HandoffSession(
    id: id, name: id, kind: 'app', atMs: at, cur: cur, posS: 12,
    title: 't', items: const [HandoffItem(_a), HandoffItem(_b, subsong: 3)]);

void main() {
  group('handoffItemFor', () {
    test('uuid nu = le fichier, sans sous-chanson', () {
      final it = handoffItemFor(_a)!;
      expect(it.toJson(), {'s': _a});
    });
    test('uuid#rang = RANG, jamais une sous-chanson', () {
      expect(handoffItemFor('$_a#13', subsongIdx: 12)!.toJson(),
          {'s': _a, 'r': 13});
    });
    test('sous-chanson résolue, 0 compris', () {
      expect(handoffItemFor(_a, resolvedSubsong: true)!.toJson(),
          {'s': _a, 'i': 0});
      expect(handoffItemFor(_a, subsongIdx: 4)!.toJson(), {'s': _a, 'i': 4});
    });
    test('fichier local: ne voyage pas', () {
      expect(handoffItemFor(null), isNull);
      expect(handoffItemFor('/x/local/a.mod'), isNull);
    });
  });

  test('aller-retour JSON, cur borné à la liste', () {
    final j = _s('mac', 100).toJson();
    final back = HandoffSession.fromJson('mac', {...j, 'cur': 99})!;
    expect(back.items.length, 2);
    expect(back.items[1].subsong, 3);
    expect(back.cur, 1);
    expect(HandoffSession.fromJson('x', {'items': []}), isNull);
  });

  test('mergeHandoff remplace NOTRE appareil et garde les plus récents', () {
    Object? v;
    for (var k = 0; k < 9; k++) {
      v = mergeHandoff(v, _s('d$k', 100 + k));
    }
    v = mergeHandoff(v, _s('d8', 500));
    final devices = (v as Map)['devices'] as Map;
    expect(devices.length, kHandoffMaxDevices);
    expect((devices['d8'] as Map)['at'], 500);
    expect(devices.containsKey('d0'), isFalse);
  });

  group('pickHandoffOffer', () {
    final v = mergeHandoff(mergeHandoff(null, _s('web', 1000)), _s('me', 400));
    test("la session d'un AUTRE appareil, plus récente que la nôtre", () {
      expect(pickHandoffOffer(v, myId: 'me', myLastAtMs: 0, nowMs: 2000)?.id,
          'web');
    });
    test('pas la nôtre, ni une plus ancienne que notre activité', () {
      expect(pickHandoffOffer(v, myId: 'web', myLastAtMs: 0, nowMs: 2000),
          isNull);
      expect(pickHandoffOffer(v, myId: 'me', myLastAtMs: 1500, nowMs: 2000),
          isNull);
    });
    test('écartée, ou trop vieille: rien', () {
      expect(
          pickHandoffOffer(v,
              myId: 'me', myLastAtMs: 0, nowMs: 2000, dismissed: 'web:1000'),
          isNull);
      expect(
          pickHandoffOffer(v,
              myId: 'me',
              myLastAtMs: 0,
              nowMs: 1000 + kHandoffMaxAge.inMilliseconds + 1),
          isNull);
    });
    test('valeur absente ou malformée: rien', () {
      expect(pickHandoffOffer(null, myId: 'me', myLastAtMs: 0, nowMs: 1), isNull);
      expect(pickHandoffOffer([1], myId: 'me', myLastAtMs: 0, nowMs: 1), isNull);
    });
  });
}
