import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/app_snack.dart';

/// Un bandeau congédié par son minuteur AVANT d'avoir été construit (app en
/// arrière-plan: aucune frame — fin du mode veille écran verrouillé) restait
/// affiché pour toujours, sourd aux touchers: son écouteur, posé dans
/// initState, n'avait jamais vu la transition visible → caché.
void main() {
  testWidgets('bandeau congédié avant sa première frame: disparaît', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox())));
    final ctx = tester.element(find.byType(Scaffold));
    AppSnack.show(ctx, 'fin du mode veille', duration: const Duration(milliseconds: 1));
    // Le minuteur part AVANT la frame qui construirait le bandeau.
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('fin du mode veille'), findsNothing);
  });

  testWidgets('un toucher ferme le bandeau', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox())));
    final ctx = tester.element(find.byType(Scaffold));
    AppSnack.show(ctx, 'message', duration: const Duration(seconds: 30));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('message'), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('message'), findsNothing);
    await tester.pump(const Duration(seconds: 30));
  });
}
