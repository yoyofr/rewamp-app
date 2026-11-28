// Les « insights » de l'écran Stats (stats_insights.dart): rythme, séries,
// découvertes, période précédente, façon d'écouter. Tout en UTC ici (`now`
// UTC ⇒ le calcul raisonne en UTC), pour ne pas dépendre du fuseau de la
// machine de test.
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/stats_insights.dart';

int _at(int y, int mo, int d, [int h = 12]) =>
    DateTime.utc(y, mo, d, h).millisecondsSinceEpoch ~/ 1000;

InsightEvent _e(int at, String k,
        {String? artist, String? album, String? platform,
        int ms = 60000, int? raw, int? dur, int? year, int? podium,
        String? client, List<String> groups = const []}) =>
    InsightEvent(at: at, ms: ms, rawMs: raw, durMs: dur, k: k, title: k,
        artist: artist, albumKey: album, platform: platform, year: year,
        podium: podium, client: client, groups: groups);

void main() {
  final now = DateTime.utc(2026, 11, 21, 18);

  test('rythme: grille jour × heure, heure et jour préférés', () {
    // Le 16 nov. 2026 est un LUNDI.
    final r = computeStatsInsights([
      _e(_at(2026, 11, 16, 9), 'a'),
      _e(_at(2026, 11, 16, 21), 'b'),
      _e(_at(2026, 11, 17, 21), 'c'),
      _e(_at(2026, 11, 18, 21), 'd'),
    ], now: now);
    expect(r.heat[0][9], 1);
    expect(r.heat[0][21], 1);
    expect(r.heat[1][21], 1);
    expect(r.favHour, 21);
    expect(r.favWeekday, 0);
  });

  test('jour record: le plus d\'écoutes, départagé par le temps', () {
    final r = computeStatsInsights([
      _e(_at(2026, 11, 10), 'a', ms: 1000),
      _e(_at(2026, 11, 10, 13), 'b', ms: 1000),
      _e(_at(2026, 11, 12), 'a', ms: 9000),
      _e(_at(2026, 11, 12, 13), 'b', ms: 9000),
    ], now: now);
    expect(r.recordDay, DateTime(2026, 11, 12));
    expect(r.recordPlays, 2);
    expect(r.recordMs, 18000);
  });

  test('séries: la plus longue de la période, et celle qui court', () {
    final ev = [
      for (final d in [1, 2, 3, 4, 10, 19, 20]) _e(_at(2026, 11, d), 't$d'),
    ];
    final r = computeStatsInsights(ev, now: now);
    expect(r.longestStreak, 4);
    // Rien le 21 (aujourd'hui): la série 19-20 court encore.
    expect(r.currentStreak, 2);
    // Une écoute aujourd'hui la prolonge; un trou d'un jour la casse.
    expect(computeStatsInsights([...ev, _e(_at(2026, 11, 21), 'x')], now: now)
        .currentStreak, 3);
    expect(computeStatsInsights(ev.take(5).toList(), now: now).currentStreak, 0);
  });

  test('découvertes: première écoute DANS la période, pas avant', () {
    final from = _at(2026, 11, 1, 0);
    final r = computeStatsInsights([
      _e(_at(2026, 10, 5), 'old', artist: 'A', album: 'al1'),
      _e(_at(2026, 11, 2), 'old', artist: 'A', album: 'al1'),
      _e(_at(2026, 11, 3), 'new1', artist: 'A', album: 'al2'),
      _e(_at(2026, 11, 4), 'new2', artist: 'B', album: 'al2'),
      _e(_at(2026, 11, 5), 'new2', artist: 'B', album: 'al2'),
    ], from: from, now: now);
    expect(r.newTracks, 2);
    expect(r.newArtists, 1);
    expect(r.newAlbums, 1);
    expect(r.discoveryShare, closeTo(3 / 4, 1e-9));
  });

  test('« depuis toujours »: ni découvertes ni période précédente', () {
    final r = computeStatsInsights([_e(_at(2026, 11, 2), 'a')], now: now);
    expect(r.newTracks, isNull);
    expect(r.discoveryShare, isNull);
    expect(r.previous, isNull);
  });

  test('période précédente: même longueur, juste avant', () {
    final from = _at(2026, 11, 11, 0), to = _at(2026, 11, 21, 0);
    final r = computeStatsInsights([
      _e(_at(2026, 10, 20), 'trop tôt'),
      _e(_at(2026, 11, 2), 'p1', ms: 5000),
      _e(_at(2026, 11, 3), 'p1', ms: 5000),
      _e(_at(2026, 11, 12), 'c1'),
    ], from: from, to: to, now: now);
    expect(r.plays, 1);
    expect(r.previous!.plays, 2);
    expect(r.previous!.ms, 10000);
    expect(r.previous!.tracks, 1);
    // Aucune écoute avant la période: rien à comparer.
    expect(
        computeStatsInsights([_e(_at(2026, 11, 12), 'c1')],
            from: from, to: to, now: now).previous,
        isNull);
  });

  test('façon d\'écouter: moyenne, jusqu\'au bout, durée inconnue ignorée', () {
    final r = computeStatsInsights([
      _e(_at(2026, 11, 2), 'a', raw: 100000, dur: 100000),
      _e(_at(2026, 11, 3), 'b', raw: 96000, dur: 100000),   // à 4 s de la fin
      _e(_at(2026, 11, 4), 'c', raw: 20000, dur: 100000),   // écourté
      _e(_at(2026, 11, 5), 'd', raw: 24000),                // durée inconnue
      _e(_at(2026, 11, 6), 'e'),                            // écoute inconnue
    ], now: now);
    expect(r.avgPlayMs, (100000 + 96000 + 20000 + 24000) ~/ 4);
    expect(r.knownCompletion, 3);
    expect(r.completed, 2);
  });

  test('en boucle: au moins 3 fois le même jour', () {
    final r = computeStatsInsights([
      for (var h = 8; h < 13; h++) _e(_at(2026, 11, 7, h), 'loop', artist: 'A'),
      _e(_at(2026, 11, 8), 'loop'), _e(_at(2026, 11, 8, 13), 'loop'),
    ], now: now);
    expect(r.loops, hasLength(1));
    expect(r.loops.single.count, 5);
    expect(r.loops.single.day, DateTime(2026, 11, 7));
  });

  test('plateformes et concentration', () {
    final r = computeStatsInsights([
      for (var i = 0; i < 6; i++) _e(_at(2026, 11, 2, i), 'c$i',
          artist: 'Hubbard', platform: 'C64'),
      for (var i = 0; i < 11; i++) _e(_at(2026, 11, 3, i), 'x$i',
          artist: 'art$i', platform: i < 2 ? 'Amiga' : null),
    ], now: now);
    expect(r.platforms.map((p) => '${p.key}:${p.plays}'), ['C64:6', 'Amiga:2']);
    expect(r.artists, 12);
    // Top 10 = Hubbard (6) + 9 artistes à 1 écoute, sur 17.
    expect(r.top10Share, closeTo(15 / 17, 1e-9));
  });

  test('par époque: décennies de SORTIE, dans l\'ordre, année absurde écartée', () {
    final r = computeStatsInsights([
      _e(_at(2026, 11, 2), 'a', year: 1987),
      _e(_at(2026, 11, 3), 'b', year: 1989),
      _e(_at(2026, 11, 4), 'c', year: 1993),
      _e(_at(2026, 11, 5), 'd', year: 0),
      _e(_at(2026, 11, 6), 'e', year: 2999),
      _e(_at(2026, 11, 7), 'f'),
    ], now: now);
    expect(r.decades.map((d) => '${d.key}:${d.plays}'), ['1980:2', '1990:1']);
  });

  test('podiums par rang et appareils, « unknown » ignoré', () {
    final r = computeStatsInsights([
      _e(_at(2026, 11, 2), 'a', podium: 1, client: 'macos'),
      _e(_at(2026, 11, 3), 'a', podium: 1, client: 'web'),
      _e(_at(2026, 11, 4), 'b', podium: 3, client: 'web'),
      _e(_at(2026, 11, 5), 'c', podium: 7, client: 'unknown'),
      _e(_at(2026, 11, 6), 'd'),
    ], now: now);
    expect(r.podium, [2, 0, 1]);
    expect(r.clients.map((c) => '${c.key}:${c.plays}'), ['web:2', 'macos:1']);
    // Linux arrive aussi par architecture (mig serveur 305): une seule famille.
    final l = computeStatsInsights([
      _e(_at(2026, 11, 2), 'a', client: 'linux'),
      _e(_at(2026, 11, 3), 'b', client: 'linux-arm64'),
      _e(_at(2026, 11, 4), 'c', client: 'linux-x64'),
    ], now: now);
    expect(l.clients.map((c) => '${c.key}:${c.plays}'), ['linux:3']);
  });

  test('aucune écoute: rien ne plante', () {
    final r = computeStatsInsights(const [], now: now);
    expect(r.plays, 0);
    expect(r.favHour, isNull);
    expect(r.recordDay, isNull);
    expect(r.currentStreak, 0);
    expect(r.top10Share, isNull);
  });

  test('groupes demoscene: une écoute compte pour CHACUN de ses groupes', () {
    final r = computeStatsInsights([
      _e(_at(2026, 11, 10), 'a', groups: ['Razor 1911']),
      _e(_at(2026, 11, 11), 'a', groups: ['Razor 1911']),
      // Coproduction: les deux groupes, et un doublon ne compte qu'une fois.
      _e(_at(2026, 11, 12), 'b', groups: ['Fairlight', 'Razor 1911', 'Fairlight']),
      _e(_at(2026, 11, 13), 'c'),
    ], now: now);
    expect([for (final g in r.groups) (g.key, g.plays)],
        [('Razor 1911', 3), ('Fairlight', 1)]);
  });
}
