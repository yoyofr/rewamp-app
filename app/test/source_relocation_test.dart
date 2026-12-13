import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/rewamp_db.dart';

/// Même fichier à une autre adresse = déplacement, jamais un remplacement:
/// la purge d'un album en archive se faisait à CHAQUE piste quand le serveur a
/// fait de son miroir l'url principale (Atelier Annie jw_2sf, 2026-11-07).
void main() {
  const joshw = 'https://2sf.joshw.info/a/Atelier%20Annie%20-%20Alchemists'
      '%20of%20Sera%20Island%20%5bNDS%5d.7z';
  const mirror = 'https://files.rewamp.app/2sf/a/Atelier%20Annie%20-%20'
      'Alchemists%20of%20Sera%20Island%20%5bNDS%5d.7z';

  test('origine → miroir, même nom: déplacement', () {
    expect(RewampDb.sourceUrlIsRelocation(joshw, mirror), isTrue);
  });

  test('encodage différent du même nom: déplacement', () {
    expect(
        RewampDb.sourceUrlIsRelocation(
            'https://a.example/x/My%20Song.7z', 'https://b.example/My Song.7z'),
        isTrue);
  });

  test('autre nom de fichier: remplacement', () {
    expect(
        RewampDb.sourceUrlIsRelocation(
            'https://a.example/x/Album.7z', 'https://a.example/x/Album (fix).7z'),
        isFalse);
  });

  test('override: jamais un déplacement', () {
    expect(
        RewampDb.sourceUrlIsRelocation('https://a.example/x/song.mod',
            'https://files.rewamp.app/overrides/abc/song.mod'),
        isFalse);
  });

  test('url identique ou vide: rien', () {
    expect(RewampDb.sourceUrlIsRelocation(joshw, joshw), isFalse);
    expect(RewampDb.sourceUrlIsRelocation(null, joshw), isFalse);
    expect(RewampDb.sourceUrlIsRelocation(joshw, ''), isFalse);
  });

  group('AMP: downmod.php?index=N became module/N (2026-12-08)', () {
    const oldForm = 'https://amp.dascene.net/downmod.php?index=69';
    const newForm = 'https://amp.dascene.net/module/69';

    test('same module number: relocation, both ways', () {
      expect(RewampDb.sourceUrlIsRelocation(oldForm, newForm), isTrue);
      expect(RewampDb.sourceUrlIsRelocation(newForm, oldForm), isTrue);
    });

    test('another module number: not a relocation', () {
      expect(
          RewampDb.sourceUrlIsRelocation(
              oldForm, 'https://amp.dascene.net/module/690'),
          isFalse);
      expect(
          RewampDb.sourceUrlIsRelocation(
              'https://amp.dascene.net/downmod.php?index=6', newForm),
          isFalse);
    });

    test('the number is read on amp.dascene.net only, in both forms', () {
      expect(RewampDb.ampModuleIdOf(oldForm), '69');
      expect(RewampDb.ampModuleIdOf(newForm), '69');
      expect(RewampDb.ampModuleIdOf('https://other.example/module/69'), isNull);
      expect(RewampDb.ampModuleIdOf('https://amp.dascene.net/module/abc'),
          isNull);
      expect(RewampDb.ampModuleIdOf('https://amp.dascene.net/downmod.php'),
          isNull);
      expect(
          RewampDb.ampModuleIdOf('https://amp.dascene.net/detail.php?view=69'),
          isNull);
    });

    test('same number on another host: not a relocation', () {
      expect(
          RewampDb.sourceUrlIsRelocation(
              oldForm, 'https://other.example/module/70'),
          isFalse);
    });
  });

  test('AMP former address is downloaded from the current one', () {
    expect(
        RewampDb.canonicalSourceUrl(
            'https://amp.dascene.net/downmod.php?index=69'),
        'https://amp.dascene.net/module/69');
    expect(
        RewampDb.canonicalSourceUrl(
            'http://amp.dascene.net/downmod.php?index=69&x=1'),
        'https://amp.dascene.net/module/69');
    // Everything else is left alone.
    for (final url in [
      'https://amp.dascene.net/module/69',
      'https://amp.dascene.net/downmod.php',
      'https://other.example/downmod.php?index=69',
      'https://files.rewamp.app/amp/M/MOD.x.gz',
    ]) {
      expect(RewampDb.canonicalSourceUrl(url), url);
    }
    expect(RewampDb.canonicalSourceUrl(null), isNull);
  });

  group('AMP: a passing 403 gets one delayed retry', () {
    test('403 from AMP only', () {
      expect(
          RewampDb.isPassingForbidden(403, 'https://amp.dascene.net/module/69'),
          isTrue);
      expect(
          RewampDb.isPassingForbidden(403, 'https://AMP.dascene.net/module/69'),
          isTrue);
    });
    test('other statuses and other hosts are real answers', () {
      expect(
          RewampDb.isPassingForbidden(404, 'https://amp.dascene.net/module/69'),
          isFalse);
      expect(
          RewampDb.isPassingForbidden(429, 'https://amp.dascene.net/module/69'),
          isFalse);
      expect(
          RewampDb.isPassingForbidden(403, 'https://files.rewamp.app/modland/a'),
          isFalse);
      expect(RewampDb.isPassingForbidden(403, 'not a url ::'), isFalse);
    });
  });
}
