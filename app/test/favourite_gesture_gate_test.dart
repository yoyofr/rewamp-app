import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/player_controller.dart';

/// The player re-reads the heart on every database change, and a heart
/// gesture writes the database several times. A read answered before the
/// gesture's writes landed carried the OLD value; the gesture then sent that
/// value to the account, so hearting a track already in the library went out
/// as an un-heart (and the reverse), and the next sync undid the gesture.
/// The gate drops every read that overlaps a gesture; the gesture re-reads
/// once at the end.
void main() {
  test('a read started before a gesture is not applied after it', () {
    final gate = FavouriteGestureGate();
    final token = gate.readToken();   // e.g. a re-read from the track load
    expect(token, isNotNull);
    gate.begin();                     // the user taps the heart
    expect(gate.stillValid(token!), isFalse,
        reason: 'the read may predate the gesture writes');
    expect(gate.end(), isTrue);
    expect(gate.stillValid(token), isFalse,
        reason: 'still stale once the gesture is over');
  });

  test('no read is started while a gesture runs', () {
    final gate = FavouriteGestureGate();
    gate.begin();
    expect(gate.readToken(), isNull,
        reason: 'its own writes trigger re-reads that would race them');
    gate.end();
    expect(gate.readToken(), isNotNull);
  });

  test('a read with nothing in between is applied', () {
    final gate = FavouriteGestureGate();
    final token = gate.readToken()!;
    expect(gate.stillValid(token), isTrue);
  });

  test('overlapping gestures: re-read only after the last one ends', () {
    final gate = FavouriteGestureGate();
    gate.begin();
    gate.begin();                     // a quick second tap
    expect(gate.end(), isFalse);
    expect(gate.readToken(), isNull);
    expect(gate.end(), isTrue);
    expect(gate.readToken(), isNotNull);
  });

  test('an unbalanced end never goes negative', () {
    final gate = FavouriteGestureGate();
    expect(gate.end(), isTrue);
    gate.begin();
    expect(gate.readToken(), isNull);
  });
}
