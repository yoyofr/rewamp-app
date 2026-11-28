import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/l10n/app_localizations.dart';
import 'package:rewamp/load_error.dart';
import 'package:rewamp/network_status.dart';

/// Le bandeau « Hors ligne » prend de la hauteur en haut de l'app: ce qui est
/// dessous doit voir sa TAILLE réduite d'autant dans MediaQuery, pas seulement
/// ses contraintes. Le lecteur plein écran se dimensionne sur
/// MediaQuery.size: avec la taille de l'écran entier il débordait de la
/// hauteur du bandeau et sa rangée de boutons sortait de l'écran (iPhone hors
/// ligne, 2026-11-18).
void main() {
  Size? seen;
  BoxConstraints? got;

  Widget app() => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => NetworkBanner(child: child!),
        home: LayoutBuilder(builder: (context, c) {
          seen = MediaQuery.sizeOf(context);
          got = c;
          return const SizedBox.expand();
        }),
      );

  tearDown(() => NetworkStatus.instance.value = NetIssue.none);

  testWidgets('sans bandeau: la taille est celle de l\'écran', (t) async {
    NetworkStatus.instance.value = NetIssue.none;
    await t.pumpWidget(app());
    expect(seen, equals(got!.biggest));
    expect(seen, equals(t.view.physicalSize / t.view.devicePixelRatio));
  });

  testWidgets('hors ligne: la taille vue est la place sous le bandeau', (t) async {
    NetworkStatus.instance.value = NetIssue.offline;
    await t.pumpWidget(app());
    final screen = t.view.physicalSize / t.view.devicePixelRatio;
    expect(got!.biggest.height, lessThan(screen.height));
    expect(seen, equals(got!.biggest));
  });
}
