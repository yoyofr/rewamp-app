import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/country_names.dart';

/// Le serveur rend des CODES ISO pour `country`, d'autres champs encore des
/// noms anglais (`countries`, hub de collection): seuls les codes se
/// traduisent, le reste passe tel quel.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('code traduit par le système, nom libre inchangé', () async {
    const ch = MethodChannel('rewamp/country_names');
    String? asked;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ch, (call) async {
      asked = (call.arguments as Map)['lang'] as String;
      return {'NL': 'Pays-Bas', 'GB': 'Royaume-Uni'};
    });
    expect(countryName('NL'), 'NL', reason: 'rien de chargé: valeur brute');
    CountryNames.instance.ensure('fr');
    await Future<void>.delayed(Duration.zero);
    expect(asked, 'fr');
    expect(countryName('NL'), 'Pays-Bas');
    expect(countryName('gb'), 'Royaume-Uni');
    expect(countryName('United Kingdom'), 'United Kingdom');
    expect(countryName('ZZ'), 'ZZ');
  });
}
