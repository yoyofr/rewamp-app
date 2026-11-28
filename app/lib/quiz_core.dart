// Blind test — le TIRAGE et le SCORE, purs. PORTAGE de webapp/quizcore.js:
// une même graine doit donner le MÊME quiz sur le web et dans l'app (lien
// d'un quiz sur mesure partagé, série du jour tirée localement quand le
// serveur n'en a pas). Les règles se changent dans quizcore.js D'ABORD, puis
// ici; test/quiz_core_test.dart compare les deux sur un jeu de référence
// généré par le JS (webapp/tools/quiz_dart_fixture.mjs — à relancer).
//
// Contrat serveur: rewamp_db/docs/api_reference.md § « Blind test »
// (quiz_daily / quiz_answer / quiz_board, migs 310-311).
import 'dart:convert';
import 'dart:math' as math;

import 'quiz_fold.dart';

typedef QuizRow = Map<String, dynamic>;

const kQuizSeries = <String, List<String>>{
  'games': ['snesmusic', 'vgmrips', 'smspower', 'jw_nsf', 'jw_spc', 'jw_gbs', 'jw_gsf', 'jw_2sf', 'jw_usf', 'jw_psf', 'jw_psf2',
    'jw_ssf', 'jw_dsf', 'jw_hes', 'jw_msx', 'jw_s98', 'jw_wsr', 'jw_qsf', 'jw_pgm', 'jw_pc', 'jw_x360'],
  'scene': ['modland', 'amp', 'sceneorg'],
  'micro8': ['hvsc', 'cgsc', 'asma', 'zxart'],
  'micro16': ['sndh', 'sc68', 'unexotica', 'amp'],
};
const kQuizSeriesOrder = ['games', 'scene', 'micro8', 'micro16'];

/// Séries dont le vivier est « morceaux primés » (browse_music p_podium = 0) et non le palmarès.
const kQuizPodiumSeries = {'scene'};

/// Une ligne de browse_music au format d'une ligne de palmarès.
QuizRow quizSongItem(QuizRow r) {
  final cp = r['compo_podium'];
  return {
    ...r,
    'item_id': r['song_id'],
    'item_type': 'song',
    'production': cp is Map && cp['via'] == 'production' ? (cp['production'] ?? '').toString() : '',
  };
}

QuizRow quizPodiumItem(QuizRow r) => {...quizSongItem(r), 'album': null};

const kQuizKinds = ['album', 'artist', 'title', 'production'];
const kQuizRoundChoices = [5, 10, 20], kQuizListenChoices = [10, 20, 30];
const kQuizSizeChoices = [2, 8, 25, 0], kQuizSizeMb = 8;
const kQuizRounds = 10, kQuizListenS = 20, kQuizPoolN = 250, kQuizPastDays = 14;

/// Une ligne de vivier passe-t-elle le plafond? Taille inconnue: oui.
bool quizFitsSize(QuizRow x, int mb) {
  if (mb == 0) return true;
  final s = num.tryParse('${x['file_size'] ?? ''}');
  return !(s != null && s > mb * 1e6);
}

/// La requête du vivier d'une série: (rpc, corps, conversion des lignes).
({String fn, Map<String, dynamic> body, QuizRow Function(QuizRow) map}) quizPoolRequest(String series) =>
    kQuizPodiumSeries.contains(series)
        ? (
            fn: 'browse_music',
            body: {'p_podium': 0, 'sort_by': 'popularity', 'lim': kQuizPoolN, 'from_offset': 0, 'p_collections': kQuizSeries[series]},
            map: quizPodiumItem,
          )
        : (
            fn: 'most_popular_songs',
            body: {'n': kQuizPoolN, 'period': 'all', 'p_collections': kQuizSeries[series]},
            map: (x) => x,
          );

/// Saison des SCORES (quizcore.SEASON): 1 = phase de TEST.
const kQuizSeason = 1;
const kQuizEpoch = '2026-10-19';

// ── Dates ────────────────────────────────────────────────────────────────────
String _p2(int n) => n.toString().padLeft(2, '0');
String _fmtUtc(DateTime d) => '${d.year}-${_p2(d.month)}-${_p2(d.day)}';

/// Date LOCALE du joueur (aaaa-mm-jj).
String quizDayOf([DateTime? d]) {
  final x = d ?? DateTime.now();
  return '${x.year}-${_p2(x.month)}-${_p2(x.day)}';
}

int _utc(String day) {
  final p = day.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]).millisecondsSinceEpoch;
}

int quizDayNumber(String day) => ((_utc(day) - _utc(kQuizEpoch)) / 86400000).round() + 1;
final _dayRe = RegExp(r'^\d{4}-\d{2}-\d{2}$');
bool quizIsDay(String? s) => s != null && _dayRe.hasMatch(s);
String quizAddDays(String day, int n) => _fmtUtc(DateTime.fromMillisecondsSinceEpoch(_utc(day) + n * 86400000, isUtc: true));

/// Les jours jouables, du plus récent au plus ancien (jamais avant le n° 1).
List<String> quizPastDays([String? today, int n = kQuizPastDays]) {
  final t = today ?? quizDayOf();
  final out = <String>[];
  for (var i = 0; i < n; i++) {
    final s = quizAddDays(t, -i);
    if (quizDayNumber(s) < 1) break;
    out.add(s);
  }
  return out;
}

String quizMonthOf(String day) => day.substring(0, 7);
String quizShiftMonth(String month, int n) {
  final p = month.split('-').map(int.parse).toList();
  final d = DateTime.utc(p[0], p[1] + n, 1);
  return '${d.year}-${_p2(d.month)}';
}

/// Les cases d'un mois « aaaa-mm », semaines du LUNDI: null = case vide.
List<String?> quizMonthCells(String month) {
  final p = month.split('-').map(int.parse).toList();
  final first = DateTime.utc(p[0], p[1], 1), n = DateTime.utc(p[0], p[1] + 1, 0).day;
  final lead = (first.weekday + 6) % 7; // DateTime: lundi = 1
  return [
    ...List<String?>.filled(lead, null),
    for (var d = 1; d <= n; d++) '${p[0]}-${_p2(p[1])}-${_p2(d)}',
  ];
}

// ── Générateur à graine (xmur3 + mulberry32), au bit près du JS ─────────────
int _s32(int x) => x.toSigned(32);
int _u32(int x) => x & 0xFFFFFFFF;
int _imul(int a, int b) => _s32(_u32(a) * _u32(b));

double Function() quizRng(String seed) {
  final cu = seed.codeUnits;
  var h = _s32(1779033703 ^ cu.length);
  for (final c in cu) {
    h = _imul(h ^ c, 3432918353);
    final u = _u32(h);
    h = _s32((u << 13) | (u >> 19));
  }
  int sh(int x, int n) => _u32(x) >> n;
  var a = _u32(_imul(h ^ sh(h, 16), 2246822507) ^ _imul(h ^ sh(h, 13), 3266489909));
  return () {
    a = _s32(a + 0x6D2B79F5);
    var t = _imul(a ^ sh(a, 15), 1 | a);
    t = _s32(_s32(t + _imul(t ^ sh(t, 7), 61 | t)) ^ t);
    return _u32(t ^ sh(t, 14)) / 4294967296;
  };
}

// ── Comparaison de libellés ──────────────────────────────────────────────────
final _ws = RegExp(r'\s+');
String _norm(String? s) => (s ?? '').toLowerCase().replaceAll(_ws, ' ').trim();
String _artistsOf(QuizRow x) => ((x['artist_names'] as List?) ?? const []).join(', ');

/// NFKD sans diacritiques (table générée, quiz_fold.dart).
String quizFold(String s) {
  final b = StringBuffer();
  for (final c in s.codeUnits) {
    if (c >= 0x300 && c <= 0x36F) continue;
    final f = c < 0x80 ? null : kQuizFold[c];
    b.write(f ?? String.fromCharCode(c));
  }
  return b.toString();
}

final _paren = RegExp(r'\([^)]*\)|\[[^\]]*\]');
final _nonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
String _canon(String? s) => quizFold((s ?? '').toLowerCase()).replaceAll(_paren, ' ').replaceAll(_nonWord, ' ').trim();
final _sequel = RegExp(r'^(\d+|[ivx]+|two|three|four|five|six|seven|eight|nine|ten)$');

bool _sameTitle(String a, String b) {
  final x = _canon(a).split(' ').where((w) => w.isNotEmpty).toList();
  final y = _canon(b).split(' ').where((w) => w.isNotEmpty).toList();
  if (x.isEmpty || y.isEmpty) return false;
  final (short, long) = x.length <= y.length ? (x, y) : (y, x);
  for (var i = 0; i < short.length; i++) {
    if (long[i] != short[i]) return false;
  }
  if (short.length == long.length) return true;
  return !_sequel.hasMatch(long[short.length]);
}

/// Vrai si `b` pourrait être tenu pour `a` (un leurre ne doit jamais être une seconde bonne réponse).
bool quizSameAnswer(String kind, String a, String b) {
  if (kind == 'artist') {
    final x = a.split(',').map(_norm).where((n) => n.isNotEmpty).toSet();
    return b.split(',').map(_norm).any(x.contains);
  }
  final pa = a.split(' / '), pb = b.split(' / ');
  return pa.any((p) => pb.any((q) => _sameTitle(p, q)));
}

Map<String, String> _labelsOf(QuizRow x) {
  final isAlbum = x['item_type'] == 'album';
  String s(Object? v) => v == null ? '' : v.toString();
  final album = isAlbum ? (s(x['title']).isNotEmpty ? s(x['title']) : s(x['album'])) : s(x['album']);
  return {
    'album': album,
    'artist': _artistsOf(x),
    'title': x['item_type'] == 'song' ? s(x['title']) : '',
    'production': s(x['production']),
  };
}

/// Une question: un extrait et quatre libellés. Les champs `row`… sont
/// remplis par l'écran (piste résolue, départ, verdict du serveur).
class QuizQuestion {
  final String kind;
  final QuizRow item;
  String? answer; // null pour une série du serveur avant son verdict
  final List<String> choices;
  final double trackPick;

  /// Série du serveur: piste NOMMÉE, départ figé, rang de la question.
  final String? track;
  final num? start;
  int idx;

  QuizQuestion({
    required this.kind,
    required this.item,
    required this.answer,
    required this.choices,
    required this.trackPick,
    this.track,
    this.start,
    this.idx = 0,
  });

  /// Une question de `quiz_daily` (sans réponse).
  static QuizQuestion? fromServer(Object? j, int idx) {
    if (j is! Map || j['item'] is! Map || j['choices'] is! List || (j['choices'] as List).length != 4) return null;
    return QuizQuestion(
      kind: (j['kind'] ?? 'title').toString(),
      item: Map<String, dynamic>.from(j['item'] as Map),
      answer: j['answer']?.toString(),
      choices: [for (final c in j['choices'] as List) c.toString()],
      trackPick: (j['trackPick'] as num?)?.toDouble() ?? 0,
      track: j['track']?.toString(),
      start: j['start'] as num?,
      idx: idx,
    );
  }
}

/// Les questions d'une partie (quizcore.buildQuestions, au bit près).
List<QuizQuestion> quizBuildQuestions(List<QuizRow> pool, String seed,
    {int rounds = kQuizRounds, List<String>? kinds, Set<String>? exclude}) {
  bool may(String k) => kinds == null || kinds.contains(k);
  String id(QuizRow x) => '${x['item_id']}';
  final all = [
    for (final x in pool)
      () {
        final r = quizRng('$seed|${id(x)}');
        return (x: x, l: _labelsOf(x), k: r(), r1: r(), r2: r());
      }(),
  ]..sort((a, b) {
      final c = a.k.compareTo(b.k);
      return c != 0 ? c : id(a.x).compareTo(id(b.x));
    });
  final out = <QuizQuestion>[];
  final used = <String>{};
  for (final e in all) {
    if (out.length >= rounds) break;
    final x = e.x, l = e.l;
    if (exclude?.contains(id(x)) ?? false) continue;
    final demo = l['production']!.isNotEmpty && _norm(l['production']) != _norm(l['title']) && e.r2 < .5 ? ['production'] : <String>[];
    final album = l['album']!.isNotEmpty && (x['item_type'] == 'album' || _norm(l['album']) != _norm(l['title'])) ? ['album'] : <String>[];
    final order = [...demo, ...album, ...(e.r1 < .5 ? ['artist', 'title'] : ['title', 'artist'])]
        .where((k) => l[k]!.isNotEmpty && may(k));
    for (final kind in order) {
      final answer = l[kind]!, key = '$kind|${_norm(answer)}';
      if (answer.isEmpty || used.contains(key)) continue;
      final seen = {_norm(answer)}, same = <String>[], other = <String>[];
      final cands = [
        for (final o in all)
          if (!identical(o.x, x) && o.l[kind]!.isNotEmpty) (o: o, k: quizRng('$seed|${id(x)}|${id(o.x)}')()),
      ]..sort((p, q) {
          final c = p.k.compareTo(q.k);
          return c != 0 ? c : id(p.o.x).compareTo(id(q.o.x));
        });
      for (final c in cands) {
        final v = c.o.l[kind]!, k = _norm(v);
        if (seen.contains(k) || quizSameAnswer(kind, answer, v)) continue;
        seen.add(k);
        final pf = c.o.x['platform'];
        (pf != null && pf != '' && pf == x['platform'] ? same : other).add(v);
      }
      final decoys = [...same, ...other].take(3).toList();
      if (decoys.length < 3) continue;
      used.add(key);
      final choices = [...decoys]..insert((e.r2 * 4).floor(), answer);
      out.add(QuizQuestion(kind: kind, item: x, answer: answer, choices: choices, trackPick: e.r1));
      break;
    }
  }
  return out;
}

/// Où commence l'extrait (secondes): entre 10 % et 55 % du morceau, ou l'intro une fois sur quatre.
int quizClipStart(num dur, double pick, [int listen = kQuizListenS, double maxStart = double.infinity]) {
  if (!(dur >= listen * 2.5) || !(maxStart > 0)) return 0;
  final f = (pick * 7.31) % 1;
  if (f < .25) return 0;
  return math.min(math.min(dur * (.10 + .45 * f), dur - listen - 5), maxStart).floor();
}

/// Départ le plus tardif qu'un format supporte sans faire attendre (moteurs qui ÉMULENT le saut).
double quizMaxStartFor(QuizRow? entry) {
  final name = '${entry?['filename'] ?? entry?['file_name'] ?? ''}'.toLowerCase();
  final fe = entry?['format_ext'];
  final ext = (fe != null && '$fe'.isNotEmpty ? '$fe' : (name.contains('.') ? name.split('.').last : '')).toLowerCase();
  if (entry?['collection'] == 'unexotica') return 0;
  if (const ['sid', 'psid', 'rsid', 'mus'].contains(ext)) return 25;
  return double.infinity;
}

/// Points d'une réponse juste — MÊME formule que le serveur (quiz_answer).
const kQuizPointsMax = 100, kQuizPointsMin = 60, kQuizGraceShare = 0.25;
int quizPointsFor(bool correct, num seconds, [int limit = kQuizListenS]) {
  if (!correct) return 0;
  final s = math.min(limit.toDouble(), math.max(0.0, seconds.toDouble()));
  final grace = limit * kQuizGraceShare;
  return s <= grace ? kQuizPointsMax : (kQuizPointsMax - (kQuizPointsMax - kQuizPointsMin) * (s - grace) / (limit - grace)).round();
}

/// Bilan d'une partie. `marks` = '1'/'0' par question jouée.
({int n, int c, int p, int pct, String g}) quizSummarize(String marks, int points) {
  final n = marks.length, c = '1'.allMatches(marks).length;
  return (n: n, c: c, p: points, pct: n > 0 ? (c * 100 / n).round() : 0, g: marks);
}

String quizGridOf(String marks) => marks.split('').map((m) => m == '1' ? '🟢' : '🔴').join();

// ── Résultats { "série|jour": { p, c, n, g, at } } ──────────────────────────
typedef QuizResults = Map<String, Map<String, dynamic>>;
int _at(Map? v) => (v?['at'] as num?)?.toInt() ?? 0;

/// Tri STABLE (List.sort ne l'est pas): l'ordre d'égalité est celui du JS.
List<T> _stableSorted<T>(List<T> l, int Function(T, T) cmp) {
  final ix = [for (var i = 0; i < l.length; i++) (i, l[i])]..sort((a, b) {
      final c = cmp(a.$2, b.$2);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
  return [for (final e in ix) e.$2];
}

/// Fusion: le PREMIER résultat d'un jour fait foi.
QuizResults quizMergeResults(QuizResults a, QuizResults b, [int max = 6000]) {
  final out = {...a};
  for (final e in b.entries) {
    if (!out.containsKey(e.key) || _at(e.value) < _at(out[e.key])) out[e.key] = e.value;
  }
  final keep = _stableSorted(out.entries.toList(), (x, y) => _at(y.value) - _at(x.value)).take(max);
  return {for (final e in keep) e.key: e.value};
}

/// Statistiques de toutes les séries du jour jouées (quizcore.quizStats).
class QuizSeriesStats {
  int games = 0, right = 0, asked = 0, points = 0, perfect = 0, pct = 0;
  Map<String, int> toJson() => {'games': games, 'right': right, 'asked': asked, 'points': points, 'perfect': perfect, 'pct': pct};
}

class QuizStats {
  final int games, right, asked, pct, points, perfect, days, available, done, streak, bestStreak;
  final Map<String, QuizSeriesStats> series;
  QuizStats(this.games, this.right, this.asked, this.pct, this.points, this.perfect, this.days, this.available, this.done,
      this.streak, this.bestStreak, this.series);
}

QuizStats quizStats(QuizResults results, [String? today]) {
  final t = today ?? quizDayOf();
  final series = {for (final s in kQuizSeriesOrder) s: QuizSeriesStats()};
  final days = <String>{};
  var games = 0, right = 0, asked = 0, points = 0, perfect = 0;
  for (final e in results.entries) {
    final parts = e.key.split('|');
    final st = series[parts[0]], r = e.value;
    final n = (r['n'] as num?)?.toInt() ?? 0;
    if (st == null || parts.length < 2 || !quizIsDay(parts[1]) || n == 0) continue;
    final c = (r['c'] as num?)?.toInt() ?? 0, p = (r['p'] as num?)?.toInt() ?? 0;
    games++; right += c; asked += n; points += p; if (c == n) perfect++;
    st.games++; st.right += c; st.asked += n; st.points += p; if (c == n) st.perfect++;
    days.add(parts[1]);
  }
  for (final st in series.values) {
    st.pct = st.asked > 0 ? (st.right * 100 / st.asked).round() : 0;
  }
  final sorted = days.toList()..sort();
  var best = 0, run = 0;
  String? prev;
  for (final d in sorted) {
    run = prev != null && quizAddDays(prev, 1) == d ? run + 1 : 1;
    best = math.max(best, run);
    prev = d;
  }
  var streak = 0;
  for (var d = days.contains(t) ? t : quizAddDays(t, -1); days.contains(d); d = quizAddDays(d, -1)) {
    streak++;
  }
  final span = math.max(0, quizDayNumber(t));
  return QuizStats(games, right, asked, asked > 0 ? (right * 100 / asked).round() : 0, points, perfect, days.length,
      span * kQuizSeriesOrder.length, games, streak, best, series);
}

// ── Scores sur le compte: une clé user_state par ANNÉE, compacte ────────────
final _t0 = DateTime.utc(2026, 1, 1).millisecondsSinceEpoch;

Map<String, dynamic> quizPackYear(QuizResults results, int year) {
  final d = <String, Map<String, String>>{};
  for (final e in results.entries) {
    final parts = e.key.split('|'), r = e.value;
    final n = (r['n'] as num?)?.toInt() ?? 0;
    if (!kQuizSeries.containsKey(parts[0]) || parts.length < 2 || !quizIsDay(parts[1]) || int.parse(parts[1].substring(0, 4)) != year || n == 0) {
      continue;
    }
    final day = parts[1];
    final bitsStr = '${r['g'] ?? ''}'.split('').map((c) => c == '1' ? '1' : '0').join();
    final bits = int.parse(bitsStr.isEmpty ? '0' : bitsStr, radix: 2);
    final at = r['at'] == null || r['at'] == 0 ? _t0 : _at(r);
    final mins = math.max(0, ((at - _t0) / 60000).round());
    (d[parts[0]] ??= {})[day.substring(5, 7) + day.substring(8, 10)] =
        [(r['p'] as num?)?.toInt() ?? 0, (r['c'] as num?)?.toInt() ?? 0, n, bits.toRadixString(36), mins.toRadixString(36)].join('.');
  }
  return {'v': 2, 'd': d};
}

QuizResults quizUnpackYear(Object? value, int year) {
  final out = <String, Map<String, dynamic>>{};
  final d = value is Map ? value['d'] : null;
  if (d is! Map) return out;
  num numOr0(String s) => num.tryParse(s) ?? 0;
  for (final se in d.entries) {
    final s = '${se.key}';
    if (!kQuizSeries.containsKey(s) || se.value is! Map) continue;
    for (final de in (se.value as Map).entries) {
      final md = '${de.key}';
      if (md.length < 4) continue;
      final f = '${de.value}'.split('.');
      String at(int i) => i < f.length ? f[i] : '';
      final day = '$year-${md.substring(0, 2)}-${md.substring(2, 4)}';
      final n = numOr0(at(2)).toInt();
      if (!quizIsDay(day) || !(n > 0) || n > 40) continue;
      final g = (int.tryParse(at(3), radix: 36) ?? 0).toRadixString(2).padLeft(n, '0');
      out['$s|$day'] = {
        'p': numOr0(at(0)),
        'c': math.min(numOr0(at(1)), n),
        'n': n,
        'g': g.substring(g.length - n),
        'at': _t0 + (int.tryParse(at(4), radix: 36) ?? 0) * 60000,
      };
    }
  }
  return out;
}

// ── Quiz sur mesure: critères ⇄ lien (#/quiz/custom/<graine>?…) ─────────────
const kQuizListDims = [
  ('g', 'groups', 'group'),
  ('pa', 'parties', 'party'),
  ('ch', 'chips', 'chip'),
  ('pu', 'publishers', 'publisher'),
  // `game-genre` (mig serveur 314): vocabulaire FERMÉ de 30 genres, en anglais.
  ('ge', 'genres', 'game-genre'),
];
const kQuizMaxPicks = 12, kQuizMaxCombos = 12, kQuizMaxAlbums = 20;
final _uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$', caseSensitive: false);
final _pipeTilde = RegExp(r'[|~]');
String _cleanName(Object? s) {
  final v = '${s ?? ''}'.replaceAll(_pipeTilde, ' ').replaceAll(_ws, ' ').trim();
  return v.length > 120 ? v.substring(0, 120) : v;
}

typedef QuizEntity = ({String id, String name});

class QuizCriteria {
  List<String> series, cols, platforms, kinds;
  int? y0, y1;
  bool podium;
  List<QuizEntity> artists, albums;
  int n, d, mb;
  Map<String, List<String>> lists; // groups / parties / chips / publishers

  QuizCriteria({
    this.series = const [],
    this.cols = const [],
    this.platforms = const [],
    this.kinds = kQuizKinds,
    this.y0,
    this.y1,
    this.podium = false,
    this.artists = const [],
    this.albums = const [],
    this.n = kQuizRounds,
    this.d = kQuizListenS,
    this.mb = kQuizSizeMb,
    Map<String, List<String>>? lists,
  }) : lists = lists ?? {for (final l in kQuizListDims) l.$2: <String>[]};

  /// Lu depuis les paramètres du lien. Tout est BORNÉ: le lien vient de n'importe où.
  factory QuizCriteria.fromParams(Map<String, String> p) {
    List<String> list(String? v, bool Function(String) ok) => (v ?? '').split(',').where(ok).toList();
    List<String> names(String? v) =>
        (v ?? '').split('|').map(_cleanName).where((x) => x.isNotEmpty).toSet().take(kQuizMaxPicks).toList();
    List<QuizEntity> ents(String? v, [int max = kQuizMaxPicks]) => (v ?? '')
        .split('|')
        .map((x) {
          final i = x.indexOf('~');
          return i < 0 ? (id: x, name: '') : (id: x.substring(0, i), name: _cleanName(x.substring(i + 1)));
        })
        .where((e) => _uuid.hasMatch(e.id))
        .take(max)
        .toList();
    int? year(String? v) {
      final n = double.tryParse((v ?? '').trim())?.truncate();
      return n != null && n >= 1970 && n <= 2100 ? n : null;
    }

    int? asInt(String? v) {
      final x = double.tryParse((v ?? '').trim());
      return x != null && x == x.truncateToDouble() ? x.toInt() : null;
    }

    final kinds = list(p['k'], kQuizKinds.contains);
    final n = asInt(p['n']), d = asInt(p['d']), mb = asInt(p['mb']);
    return QuizCriteria(
      series: list(p['s'], kQuizSeries.containsKey),
      cols: list(p['c'], RegExp(r'^[a-z0-9_]{2,32}$').hasMatch).take(40).toList(),
      platforms: names(p['pf']),
      y0: year(p['y0']),
      y1: year(p['y1']),
      podium: p['pod'] == '1',
      artists: ents(p['ar']),
      albums: ents(p['al'], kQuizMaxAlbums),
      kinds: kinds.isNotEmpty ? kinds : [...kQuizKinds],
      n: kQuizRoundChoices.contains(n) ? n! : kQuizRounds,
      d: kQuizListenChoices.contains(d) ? d! : kQuizListenS,
      mb: p['mb'] != null && kQuizSizeChoices.contains(mb) ? mb! : kQuizSizeMb,
      lists: {for (final l in kQuizListDims) l.$2: names(p[l.$1])},
    );
  }

  /// Les paramètres du lien, encodés EXACTEMENT comme URLSearchParams.toString().
  String toParams() {
    final q = <(String, String)>[];
    String ents(List<QuizEntity> l) => l.map((e) => '${e.id}~${_cleanName(e.name)}').join('|');
    if (series.isNotEmpty) q.add(('s', series.join(',')));
    if (cols.isNotEmpty) q.add(('c', cols.join(',')));
    if (platforms.isNotEmpty) q.add(('pf', platforms.map(_cleanName).join('|')));
    if (y0 != null && y0 != 0) q.add(('y0', '$y0'));
    if (y1 != null && y1 != 0) q.add(('y1', '$y1'));
    if (podium) q.add(('pod', '1'));
    if (artists.isNotEmpty) q.add(('ar', ents(artists)));
    if (albums.isNotEmpty) q.add(('al', ents(albums)));
    for (final l in kQuizListDims) {
      final v = lists[l.$2] ?? const [];
      if (v.isNotEmpty) q.add((l.$1, v.map(_cleanName).join('|')));
    }
    if (kinds.isNotEmpty && kinds.length < kQuizKinds.length) q.add(('k', kinds.join(',')));
    if (n != kQuizRounds) q.add(('n', '$n'));
    if (d != kQuizListenS) q.add(('d', '$d'));
    if (mb != kQuizSizeMb) q.add(('mb', '$mb'));
    return q.map((e) => '${_formEncode(e.$1)}=${_formEncode(e.$2)}').join('&');
  }

  Map<String, dynamic> toJson() => {
        'series': series,
        'cols': cols,
        'platforms': platforms,
        'y0': y0,
        'y1': y1,
        'podium': podium,
        'artists': [for (final a in artists) {'id': a.id, 'name': a.name}],
        'albums': [for (final a in albums) {'id': a.id, 'name': a.name}],
        'kinds': kinds,
        'n': n,
        'd': d,
        'mb': mb,
        for (final l in kQuizListDims) l.$2: lists[l.$2] ?? const <String>[],
      };
}

/// application/x-www-form-urlencoded de URLSearchParams: alnum et `*-._`
/// intacts, espace en `+`, le reste en %XX (UTF-8, majuscules). ⚠️ Pas
/// Uri.encodeQueryComponent, qui laisse `~` — le séparateur d'un artiste.
String _formEncode(String s) {
  final b = StringBuffer();
  for (final c in utf8.encode(s)) {
    if ((c >= 0x30 && c <= 0x39) || (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A) || c == 0x2A || c == 0x2D || c == 0x2E || c == 0x5F) {
      b.writeCharCode(c);
    } else if (c == 0x20) {
      b.write('+');
    } else {
      b.write('%${c.toRadixString(16).toUpperCase().padLeft(2, '0')}');
    }
  }
  return b.toString();
}

/// Le PLAN de requêtes d'un jeu de critères (OU dans une liste, ET entre les listes).
({Map<String, dynamic> base, List<Map<String, dynamic>> combos, List<String> albums, bool tooMany}) quizCriteriaPlan(QuizCriteria c) {
  final cols = <String>{...c.series.expand((s) => kQuizSeries[s] ?? const <String>[]), ...c.cols}.toList();
  final base = <String, dynamic>{
    'sort_by': 'popularity',
    'lim': kQuizPoolN,
    'from_offset': 0,
    if (cols.isNotEmpty) 'p_collections': cols,
    if (c.platforms.length == 1) 'platform_name': c.platforms[0],
    if (c.platforms.length > 1) 'p_platforms': c.platforms,
    if (c.y0 != null && c.y0 != 0) 'year_min': c.y0,
    if (c.y1 != null && c.y1 != 0) 'year_max': c.y1,
    if (c.podium) 'p_podium': 0,
  };
  var combos = <({String? artist, List<String> tags, List<String> cats})>[(artist: null, tags: const [], cats: const [])];
  if (c.artists.isNotEmpty) {
    combos = [for (final k in combos) for (final a in c.artists) (artist: a.id, tags: k.tags, cats: k.cats)];
  }
  for (final l in kQuizListDims) {
    final values = c.lists[l.$2] ?? const [];
    if (values.isEmpty) continue;
    combos = [
      for (final k in combos)
        for (final name in values) (artist: k.artist, tags: [...k.tags, name], cats: {...k.cats, l.$3}.toList()),
    ];
  }
  final hasLists = c.artists.isNotEmpty || kQuizListDims.any((l) => (c.lists[l.$2] ?? const []).isNotEmpty);
  final albums = [for (final a in c.albums) a.id];
  final tooMany = combos.length > kQuizMaxCombos;
  return (
    base: base,
    albums: albums,
    tooMany: tooMany,
    combos: (hasLists || albums.isEmpty) && !tooMany
        ? [
            for (final k in combos)
              {
                if (k.artist != null) 'p_artist_id': k.artist,
                if (k.tags.isNotEmpty) ...{'tags': k.tags, 'tag_categories': k.cats},
              },
          ]
        : <Map<String, dynamic>>[],
  );
}

/// Fusion de listes classées (une par requête): à tour de rôle, sans doublon.
List<QuizRow> quizMergeRanked(List<List<QuizRow>> lists, [int max = kQuizPoolN * 2]) {
  final out = <QuizRow>[], seen = <Object?>{};
  for (var i = 0; out.length < max && lists.any((l) => i < l.length); i++) {
    for (final l in lists) {
      if (i < l.length && seen.add(l[i]['song_id'])) out.add(l[i]);
    }
  }
  return out.take(max).toList();
}

/// Une piste d'un album CHOISI passe-t-elle les années? Champ absent = on garde.
bool quizAlbumRowPasses(QuizRow r, QuizCriteria c) {
  final y = (r['year'] as num?)?.toInt();
  return (c.y0 == null || c.y0 == 0 || y == null || y == 0 || y >= c.y0!) && (c.y1 == null || c.y1 == 0 || y == null || y == 0 || y <= c.y1!);
}

/// Quiz enregistrés {h, name, at, del?}: union par lien, le plus récent gagne.
List<Map<String, dynamic>> quizMergeSaved(List<Map<String, dynamic>> a, List<Map<String, dynamic>> b, [int max = 60]) {
  final m = <String, Map<String, dynamic>>{};
  for (final x in [...a, ...b]) {
    final h = x['h'];
    if (h is String && h.isNotEmpty && (!m.containsKey(h) || _at(x) > _at(m[h]))) m[h] = x;
  }
  return _stableSorted(m.values.toList(), (x, y) => _at(y) - _at(x)).take(max).toList();
}
