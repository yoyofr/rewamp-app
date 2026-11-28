import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/l10n/app_localizations.dart';

/// Sur iOS et macOS, la liste des langues qu'Apple propose dans Réglages →
/// l'app → Langue vient de `CFBundleLocalizations`, PAS de `supportedLocales`.
/// Les deux plists n'y déclaraient que `en` et `fr`: l'app parle 18 langues et
/// le système n'en offrait que deux, sans le moindre avertissement au build.
///
/// ⚠️ Le test lit le PLIST, pas une constante Dart recopiée: c'est la
/// divergence entre les deux mondes qu'il surveille, et une constante partagée
/// n'existe pas ici (les plists sont lus par Xcode, jamais par Dart).
void main() {
  final expected = AppLocalizations.supportedLocales
      .map((l) => l.languageCode)
      .toSet();

  for (final path in const [
    'ios/Runner/Info.plist',
    'macos/Runner/Info.plist',
  ]) {
    test('$path déclare les ${expected.length} langues de l\'app', () {
      final xml = File(path).readAsStringSync();
      final start = xml.indexOf('<key>CFBundleLocalizations</key>');
      expect(start, isNot(-1), reason: 'clé CFBundleLocalizations absente');
      final open = xml.indexOf('<array>', start);
      final close = xml.indexOf('</array>', open);
      final declared = RegExp(r'<string>([^<]+)</string>')
          .allMatches(xml.substring(open, close))
          .map((m) => m.group(1)!)
          .toSet();
      expect(declared, equals(expected));
    });
  }

  // La page App Store, elle, ne lit PAS CFBundleLocalizations: sa liste
  // « Langues » vient des dossiers <langue>.lproj du bundle. Avec le seul
  // Base.lproj de Flutter, la fiche n'annonçait que l'anglais (constaté le
  // 2026-11-18, app en 19 langues). Chaque langue a donc un InfoPlist.strings,
  // déclaré dans le projet (variant group InfoPlist.strings + knownRegions).
  // Apple nomme certaines langues autrement que Dart.
  const lproj = {'no': 'nb', 'pt': 'pt-BR', 'zh': 'zh-Hans'};
  test('ios: un <langue>.lproj par langue, déclaré dans le projet', () {
    final pbx = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    for (final code in expected) {
      final dir = lproj[code] ?? code;
      expect(File('ios/Runner/$dir.lproj/InfoPlist.strings').existsSync(), isTrue,
          reason: '$dir.lproj/InfoPlist.strings manquant');
      expect(pbx.contains('path = $dir.lproj/InfoPlist.strings;'), isTrue,
          reason: '$dir.lproj absent du projet Xcode');
    }
  });

  // Dès qu'un <langue>.lproj existe, App Store Connect exige pour CHAQUE
  // langue une phrase d'exemple Siri par intent de INIntentsSupported
  // (ITMS-90626 sur le build 20, 2026-11-18): AppIntentVocabulary.plist.
  test('ios: phrases Siri pour chaque intent, dans chaque langue', () {
    final pbx = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    final info = File('ios/Runner/Info.plist').readAsStringSync();
    final intents = RegExp(r'<string>(IN\w+Intent)</string>')
        .allMatches(info).map((m) => m.group(1)!).toSet();
    expect(intents, isNotEmpty);
    for (final code in expected) {
      final dir = lproj[code] ?? code;
      final f = File('ios/Runner/$dir.lproj/AppIntentVocabulary.plist');
      expect(f.existsSync(), isTrue, reason: '$dir: AppIntentVocabulary.plist manquant');
      final body = f.readAsStringSync();
      for (final intent in intents) {
        expect(body.contains('<string>$intent</string>'), isTrue,
            reason: '$dir: pas de phrase pour $intent');
      }
      expect(pbx.contains('path = $dir.lproj/AppIntentVocabulary.plist;'), isTrue,
          reason: '$dir: AppIntentVocabulary.plist absent du projet Xcode');
    }
  });
}
