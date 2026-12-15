import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/rewamp_db.dart';

/// Le numéro de chanson d'un rip joshw est parfois une POSITION dans la
/// playlist (NSF: 1..N, GBS: 0..N-1), parfois un numéro de chanson ABSOLU du
/// driver, qu'on passe tel quel au moteur. Les deux arrivent sous la même
/// forme — `fichier.ext::FORMAT,$hex,titre,durée` — donc seul le FORMAT permet
/// de trancher, et une position se normalise (−1 si la liste commence à 1) là
/// où un numéro absolu ne se touche JAMAIS.
///
/// Mesuré sur « 1941: Counter Attack » (jw_hes, HC91048): les index vont de
/// `$3E` (62) à `$65` (101), sans `$00`. La règle « ça ne commence pas à 0,
/// donc c'est 1-based » retirait 1 à tout le monde, et le greffon NEZ — qui
/// ajoute 1 pour NEZSetSongNo, 1-based — jouait donc une chanson trop bas:
/// la 2e piste devait lancer la chanson 77 et lançait la 76. Modizer, lui,
/// fait `NEZSetSongNo(index_m3u + 1)` sans rien retirer.
void main() {
  const m3u1941 = '''
# @TITLE       1941: Counter Attack
HC91048.hes::HES,\$57,Opening,10,-,10
HC91048.hes::HES,\$4D,Stage 1,44,43,10
HC91048.hes::HES,\$4F,Stage 1 Boss,54,53,10
''';

  test('un M3U HES garde ses numéros absolus', () {
    final subs = RewampDb.parseM3uToSubsongs(m3u1941, '/tmp');
    expect(subs.map((s) => s.subsongIdx).toList(), [0x57, 0x4D, 0x4F],
        reason: 'le greffon NEZ ajoute 1: 0x4D = 77 doit rester 77');
  });

  test('un M3U NSF reste une POSITION et se normalise', () {
    // Contre-épreuve: là, 1 est bien la première piste.
    const m3u = '''
game.nsf::NSF,1,Title,30
game.nsf::NSF,2,Stage 1,60
''';
    final subs = RewampDb.parseM3uToSubsongs(m3u, '/tmp');
    expect(subs.map((s) => s.subsongIdx).toList(), [0, 1]);
  });

  test('une tracklist SERVEUR de .hes garde ses numéros absolus', () {
    // Le serveur republie le numéro FORMAT-NATIF lu dans le même M3U: le
    // dépliage d'album doit appliquer la même règle que le parseur local,
    // sinon un album téléchargé joue décalé alors qu'un import local non.
    final container = SearchResult.fromJson({
      'song_id': 'uuid',
      'collection': 'jw_hes',
      'title': '1941: Counter Attack',
      'filename': 'HC91048.hes',
      'format_ext': 'hes',
      'tracks': [
        {'file': 'HC91048.hes', 'subsong': 0x57, 'title': 'Opening'},
        {'file': 'HC91048.hes', 'subsong': 0x4D, 'title': 'Stage 1'},
        {'file': 'HC91048.hes', 'subsong': 0x4F, 'title': 'Stage 1 Boss'},
      ],
    });
    final rows = RewampDb.subsongRowsFromServer(container);
    expect(rows.map((r) => r.subsongIdx).toList(), [0x57, 0x4D, 0x4F]);
  });

  test('une tracklist NSF garde la normalisation 1-based', () {
    final container = SearchResult.fromJson({
      'song_id': 'uuid',
      'collection': 'jw_nsf',
      'title': 'Castlevania III',
      'filename': 'cv3.nsf',
      'format_ext': 'nsf',
      'tracks': [
        {'file': 'cv3.nsf', 'subsong': 1, 'title': 'Prelude'},
        {'file': 'cv3.nsf', 'subsong': 2, 'title': 'Beginning'},
      ],
    });
    final rows = RewampDb.subsongRowsFromServer(container);
    expect(rows.map((r) => r.subsongIdx).toList(), [0, 1]);
  });

  test('un M3U WSR garde le numéro AW tel quel, base 0 comme base 1', () {
    // « With You - Mitsumete Itai » (jw_wsr): 0..16, AW=0 est la 1re piste.
    const withYou = '''
SWJ-SHLC01.wsr::WSR,0,The Summer We Played Until Evening,3:05,,10
SWJ-SHLC01.wsr::WSR,1,If You Look Up At the Sky,2:16,,10
''';
    expect(RewampDb.parseM3uToSubsongs(withYou, '/tmp').map((s) => s.subsongIdx).toList(), [0, 1],
        reason: 'base 0: rien à retirer');
    // « Arc the Lad: Kijin Fukka » (jw_wsr): 1..N, AW=0 y est un emplacement mort.
    const arc = '''
SWJ-BANC2A.wsr::WSR,1,BGM #01,1:00,,10
SWJ-BANC2A.wsr::WSR,2,BGM #02,1:00,,10
''';
    expect(RewampDb.parseM3uToSubsongs(arc, '/tmp').map((s) => s.subsongIdx).toList(), [1, 2],
        reason: 'base 1: ne JAMAIS retirer 1, sinon la 1re ligne vise AW=0 (mort)');
  });

  // Rip joshw GBS (Balloon Kid): un M3U PAR PISTE. « 02 Intro.m3u » ne nomme
  // que la chanson 1, base 0 — la règle du minimum en concluait « base 1 » et
  // jouait la chanson 0 (Main Theme) à la place de l'Intro.
  test('un M3U GBS d\'une seule piste garde son numéro (base 0)', () {
    const m3u = 'DMG-BT-USA.gbs::GBS,1,Intro - Hirokazu Tanaka,0:13,,5\r\n';
    final subs = RewampDb.parseM3uToSubsongs(m3u, '/tmp');
    expect(subs.single.subsongIdx, 1);
  });

  test('un M3U GBS d\'album reste en base 0', () {
    const m3u = 'g.gbs::GBS,0,Main,1:22,,10\ng.gbs::GBS,8,Alice,0:07,,5\n';
    final subs = RewampDb.parseM3uToSubsongs(m3u, '/tmp');
    expect(subs.map((s) => s.subsongIdx).toList(), [0, 8]);
  });

  test('un M3U NSF d\'une seule piste reste une position base 1', () {
    const m3u = 'game.nsf::NSF,2,Stage 1,60\n';
    final subs = RewampDb.parseM3uToSubsongs(m3u, '/tmp');
    expect(subs.single.subsongIdx, 1);
  });
}
