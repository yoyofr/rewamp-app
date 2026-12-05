/// Les « insights » de l'écran Stats: rythme d'écoute, découvertes, plateformes,
/// comparaison à la période précédente, façon d'écouter, concentration.
///
/// Tout se calcule ICI, en Dart pur, à partir du flux complet des écoutes
/// (`LocalDb.statsInsightEvents`) — pas en SQL: plusieurs indicateurs regardent
/// AVANT la période (« entendu pour la première fois »), d'autres raisonnent en
/// jours LOCAUX (séries, jour record), et le même calcul existe côté web
/// (`webapp/insights.js`, à garder en phase). Testé: `stats_insights_test.dart`.
library;

/// Une écoute. [at] en secondes epoch.
class InsightEvent {
  final int at;
  /// Durée comptée (retombe sur la durée du morceau quand l'écoute réelle est
  /// inconnue).
  final int ms;
  /// Ce qui a été réellement écouté; null = inconnu.
  final int? rawMs;
  /// Durée nominale du morceau; null ou 0 = inconnue.
  final int? durMs;
  /// Identité de regroupement de la piste (voir `statsEventsCte`).
  final String k;
  final String? title;
  final String? artist;
  final String? albumKey;
  final String? platform;
  /// Année de sortie du morceau; null = inconnue.
  final int? year;
  /// Meilleur rang de podium du morceau (1-3); null = aucun, ou inconnu.
  final int? podium;
  /// Appareil de l'écoute (`ios`, `macos`, `web`…); null = inconnu.
  final String? client;
  /// Groupes demoscene du morceau (fiche catalogue); vide = aucun ou inconnu.
  final List<String> groups;
  /// Artistes du crédit, un par un (fiche catalogue); vide = inconnus, le
  /// libellé [artist] vaut alors pour un seul artiste.
  final List<String> artists;
  /// Les artistes à qui cette écoute compte: chacun de ceux du crédit.
  List<String> get credited => artists.isNotEmpty
      ? artists
      : [if (artist != null && artist!.isNotEmpty) artist!];
  const InsightEvent({
    required this.at,
    required this.ms,
    this.rawMs,
    this.durMs,
    required this.k,
    this.title,
    this.artist,
    this.albumKey,
    this.platform,
    this.year,
    this.podium,
    this.client,
    this.groups = const [],
    this.artists = const [],
  });
}

class InsightKey {
  final String key;
  final int plays;
  final int ms;
  const InsightKey(this.key, this.plays, this.ms);
}

/// Un morceau rejoué [count] fois le même jour.
class InsightLoop {
  final String title;
  final String? artist;
  final DateTime day;
  final int count;
  /// Identité de la piste (`InsightEvent.k`): de quoi la RETROUVER pour la jouer.
  final String k;
  const InsightLoop(this.title, this.artist, this.day, this.count, [this.k = '']);
}

/// Chiffres de la période PRÉCÉDENTE de même longueur.
class InsightPrevious {
  final int plays;
  final int ms;
  final int tracks;
  const InsightPrevious(this.plays, this.ms, this.tracks);
}

class StatsInsights {
  final int plays;
  final int ms;
  final int tracks;

  /// [jour de la semaine 0 = lundi … 6 = dimanche][heure 0-23], heure LOCALE.
  final List<List<int>> heat;
  final int? favHour;
  final int? favWeekday;

  final DateTime? recordDay;
  final int recordPlays;
  final int recordMs;

  /// Jours consécutifs avec au moins une écoute: la plus longue série DANS la
  /// période, et celle qui court jusqu'à aujourd'hui (ou hier), toutes
  /// écoutes confondues.
  final int longestStreak;
  final int currentStreak;

  /// Null quand la période n'a pas de début (« depuis toujours »: tout y
  /// serait une découverte).
  final int? newTracks;
  final int? newArtists;
  final int? newAlbums;
  /// Part des ÉCOUTES de la période portant sur un morceau découvert pendant
  /// elle (0..1).
  final double? discoveryShare;

  final List<InsightKey> platforms;

  /// Écoutes par DÉCENNIE de sortie (clé = première année: `1980`), dans
  /// l'ordre chronologique. Seulement les morceaux dont l'année est connue.
  final List<InsightKey> decades;

  /// Écoutes de morceaux PRIMÉS en compétition, par rang: [or, argent, bronze].
  final List<int> podium;

  /// Écoutes par appareil, quand le serveur le rend.
  final List<InsightKey> clients;

  /// Groupes demoscene les plus écoutés (5 au plus). Une écoute compte pour
  /// CHACUN des groupes de son morceau (une coproduction en a plusieurs).
  final List<InsightKey> groups;

  /// Null sans période précédente comparable (pas de début, ou aucune écoute
  /// avant la période).
  final InsightPrevious? previous;

  final int avgPlayMs;
  /// Écoutes dont on connaît la durée réelle ET celle du morceau.
  final int knownCompletion;
  final int completed;

  final List<InsightLoop> loops;

  final int artists;
  /// Part des écoutes créditées prise par les 10 premiers artistes (0..1);
  /// null sans artiste connu.
  final double? top10Share;

  const StatsInsights({
    required this.plays,
    required this.ms,
    required this.tracks,
    required this.heat,
    required this.favHour,
    required this.favWeekday,
    required this.recordDay,
    required this.recordPlays,
    required this.recordMs,
    required this.longestStreak,
    required this.currentStreak,
    required this.newTracks,
    required this.newArtists,
    required this.newAlbums,
    required this.discoveryShare,
    required this.platforms,
    required this.decades,
    required this.podium,
    required this.clients,
    this.groups = const [],
    required this.previous,
    required this.avgPlayMs,
    required this.knownCompletion,
    required this.completed,
    required this.loops,
    required this.artists,
    required this.top10Share,
  });
}

/// Une écoute est « jusqu'au bout » à 90 % de la durée du morceau (ou à moins
/// de 5 s de sa fin: un fondu, un silence final).
bool insightCompleted(int rawMs, int durMs) =>
    rawMs >= durMs * 0.9 || durMs - rawMs <= 5000;

/// L'appareil d'une écoute, ramené à sa FAMILLE: depuis la mig serveur 305 la
/// plateforme Linux arrive aussi en `linux-arm64` / `linux-x64` — tout ce qui
/// commence par `linux` est « Linux ». Null pour une valeur absente ou
/// `unknown` (client ancien).
String? insightClientKey(String? client) {
  if (client == null || client.isEmpty || client == 'unknown') return null;
  return client.startsWith('linux') ? 'linux' : client;
}

/// Seuil d'un morceau « en boucle »: au moins tant d'écoutes le même jour.
const kInsightLoopMin = 3;

int _dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

/// [events] = TOUTES les écoutes, triées par date croissante. [from]/[to] en
/// secondes epoch (null = sans borne), [now] l'instant présent — passé en
/// paramètre pour que le calcul soit testable.
StatsInsights computeStatsInsights(List<InsightEvent> events,
    {int? from, int? to, required DateTime now}) {
  final toS = to ?? (now.millisecondsSinceEpoch ~/ 1000 + 1);
  bool inPeriod(InsightEvent e) => (from == null || e.at >= from) && e.at < toS;
  DateTime local(int at) =>
      DateTime.fromMillisecondsSinceEpoch(at * 1000, isUtc: now.isUtc);

  // Premières apparitions, sur TOUT l'historique.
  final firstTrack = <String, int>{};
  final firstArtist = <String, int>{};
  final firstAlbum = <String, int>{};
  for (final e in events) {
    firstTrack.putIfAbsent(e.k, () => e.at);
    for (final a in e.credited) {
      firstArtist.putIfAbsent(a, () => e.at);
    }
    final al = e.albumKey;
    if (al != null && al.isNotEmpty) firstAlbum.putIfAbsent(al, () => e.at);
  }

  final heat = List.generate(7, (_) => List.filled(24, 0));
  final dayPlays = <int, int>{};
  final dayMs = <int, int>{};
  final dayDate = <int, DateTime>{};
  final tracks = <String>{};
  final byPlatform = <String, List<int>>{};
  final byDecade = <int, List<int>>{};
  final byClient = <String, List<int>>{};
  final byGroup = <String, List<int>>{};
  final podium = [0, 0, 0];
  final byArtist = <String, int>{};
  final loopCount = <String, int>{};
  final loopInfo = <String, InsightEvent>{};
  final loopDay = <String, DateTime>{};
  var plays = 0, ms = 0, timed = 0, timedMs = 0, known = 0, completed = 0;
  var discoveryPlays = 0;

  for (final e in events) {
    if (!inPeriod(e)) continue;
    plays++;
    ms += e.ms;
    tracks.add(e.k);
    final d = local(e.at);
    heat[d.weekday - 1][d.hour]++;
    final dk = _dayKey(d);
    dayPlays[dk] = (dayPlays[dk] ?? 0) + 1;
    dayMs[dk] = (dayMs[dk] ?? 0) + e.ms;
    dayDate[dk] = DateTime(d.year, d.month, d.day);
    final pf = e.platform;
    if (pf != null && pf.isNotEmpty) {
      final b = byPlatform.putIfAbsent(pf, () => [0, 0]);
      b[0]++;
      b[1] += e.ms;
    }
    final y = e.year;
    // Une année hors du plausible est une donnée fausse, pas une époque.
    if (y != null && y >= 1950 && y <= now.year + 1) {
      final b = byDecade.putIfAbsent(y - y % 10, () => [0, 0]);
      b[0]++;
      b[1] += e.ms;
    }
    final rank = e.podium;
    if (rank != null && rank >= 1 && rank <= 3) podium[rank - 1]++;
    final cl = insightClientKey(e.client);
    if (cl != null) {
      final b = byClient.putIfAbsent(cl, () => [0, 0]);
      b[0]++;
      b[1] += e.ms;
    }
    for (final g in e.groups.toSet()) {
      final b = byGroup.putIfAbsent(g, () => [0, 0]);
      b[0]++;
      b[1] += e.ms;
    }
    for (final a in e.credited) {
      byArtist[a] = (byArtist[a] ?? 0) + 1;
    }
    final raw = e.rawMs;
    if (raw != null && raw > 0) {
      timed++;
      timedMs += raw;
      final dur = e.durMs ?? 0;
      if (dur > 0) {
        known++;
        if (insightCompleted(raw, dur)) completed++;
      }
    }
    final lk = '${e.k}|$dk';
    loopCount[lk] = (loopCount[lk] ?? 0) + 1;
    loopInfo.putIfAbsent(lk, () => e);
    loopDay[lk] = dayDate[dk]!;
    if (from != null && (firstTrack[e.k] ?? e.at) >= from) discoveryPlays++;
  }

  // Heure et jour préférés.
  int? favHour, favWeekday;
  if (plays > 0) {
    var bestH = -1, bestW = -1;
    for (var h = 0; h < 24; h++) {
      var n = 0;
      for (var w = 0; w < 7; w++) {
        n += heat[w][h];
      }
      if (n > bestH) { bestH = n; favHour = h; }
    }
    for (var w = 0; w < 7; w++) {
      final n = heat[w].fold<int>(0, (a, b) => a + b);
      if (n > bestW) { bestW = n; favWeekday = w; }
    }
  }

  // Jour record: le plus d'écoutes, puis le plus de temps.
  DateTime? recordDay;
  var recordPlays = 0, recordMs = 0;
  dayPlays.forEach((dk, n) {
    final m = dayMs[dk] ?? 0;
    if (n > recordPlays || (n == recordPlays && m > recordMs)) {
      recordPlays = n;
      recordMs = m;
      recordDay = dayDate[dk];
    }
  });

  // Séries. Le calendrier, pas des tranches de 24 h: deux dates sont
  // consécutives quand l'une est la veille de l'autre (heure d'été comprise).
  int longestRun(Iterable<DateTime> days) {
    final sorted = days.toList()..sort();
    var best = 0, run = 0;
    DateTime? prev;
    for (final d in sorted) {
      run = (prev != null &&
              DateTime(prev.year, prev.month, prev.day + 1) == d)
          ? run + 1
          : 1;
      if (run > best) best = run;
      prev = d;
    }
    return best;
  }

  final longestStreak = longestRun(dayDate.values);
  final allDays = <int>{};
  for (final e in events) {
    allDays.add(_dayKey(local(e.at)));
  }
  var currentStreak = 0;
  var cursor = DateTime(now.year, now.month, now.day);
  // Rien aujourd'hui n'a pas encore cassé la série: elle court depuis hier.
  if (!allDays.contains(_dayKey(cursor))) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  while (allDays.contains(_dayKey(cursor))) {
    currentStreak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }

  // Découvertes.
  int? newTracks, newArtists, newAlbums;
  double? discoveryShare;
  if (from != null) {
    int firsts(Map<String, int> m) =>
        m.values.where((at) => at >= from && at < toS).length;
    newTracks = firsts(firstTrack);
    newArtists = firsts(firstArtist);
    newAlbums = firsts(firstAlbum);
    discoveryShare = plays > 0 ? discoveryPlays / plays : null;
  }

  final platforms = [
    for (final e in byPlatform.entries) InsightKey(e.key, e.value[0], e.value[1]),
  ]..sort((a, b) => b.plays != a.plays
      ? b.plays.compareTo(a.plays)
      : a.key.compareTo(b.key));

  final decades = [
    for (final e in byDecade.entries)
      InsightKey('${e.key}', e.value[0], e.value[1]),
  ]..sort((a, b) => a.key.compareTo(b.key));
  final clients = [
    for (final e in byClient.entries) InsightKey(e.key, e.value[0], e.value[1]),
  ]..sort((a, b) => b.plays != a.plays
      ? b.plays.compareTo(a.plays)
      : a.key.compareTo(b.key));

  final groups = [
    for (final e in byGroup.entries) InsightKey(e.key, e.value[0], e.value[1]),
  ]..sort((a, b) => b.plays != a.plays
      ? b.plays.compareTo(a.plays)
      : a.key.compareTo(b.key));

  // Période précédente de même longueur.
  InsightPrevious? previous;
  if (from != null && events.isNotEmpty && events.first.at < from) {
    final len = toS - from;
    final pFrom = from - len;
    var pPlays = 0, pMs = 0;
    final pTracks = <String>{};
    for (final e in events) {
      if (e.at >= pFrom && e.at < from) {
        pPlays++;
        pMs += e.ms;
        pTracks.add(e.k);
      }
    }
    previous = InsightPrevious(pPlays, pMs, pTracks.length);
  }

  final loops = [
    for (final e in loopCount.entries)
      if (e.value >= kInsightLoopMin)
        InsightLoop(loopInfo[e.key]!.title ?? '', loopInfo[e.key]!.artist,
            loopDay[e.key]!, e.value, loopInfo[e.key]!.k),
  ]..sort((a, b) => b.count != a.count
      ? b.count.compareTo(a.count)
      : b.day.compareTo(a.day));

  double? top10Share;
  if (byArtist.isNotEmpty) {
    final counts = byArtist.values.toList()..sort((a, b) => b.compareTo(a));
    final total = counts.fold<int>(0, (a, b) => a + b);
    final top = counts.take(10).fold<int>(0, (a, b) => a + b);
    top10Share = total > 0 ? top / total : null;
  }

  return StatsInsights(
    plays: plays,
    ms: ms,
    tracks: tracks.length,
    heat: heat,
    favHour: favHour,
    favWeekday: favWeekday,
    recordDay: recordDay,
    recordPlays: recordPlays,
    recordMs: recordMs,
    longestStreak: longestStreak,
    currentStreak: currentStreak,
    newTracks: newTracks,
    newArtists: newArtists,
    newAlbums: newAlbums,
    discoveryShare: discoveryShare,
    platforms: platforms.take(5).toList(),
    decades: decades,
    podium: podium,
    clients: clients,
    groups: groups.take(5).toList(),
    previous: previous,
    avgPlayMs: timed > 0 ? timedMs ~/ timed : 0,
    knownCompletion: known,
    completed: completed,
    loops: loops.take(5).toList(),
    artists: byArtist.length,
    top10Share: top10Share,
  );
}
