// Blind test — ce qui parle au réseau et ce qui se garde: séries du jour du
// serveur, verdicts, classement, viviers, scores (ici et sur le compte).
//
// Portage de la moitié « données » de webapp/quiz.js. Les SCORES vivent sous
// les MÊMES clés que le web (préférence locale à part, `user_state` du compte
// identique: `quiz.<année>` compact + `quiz` pour les quiz enregistrés), donc
// une série jouée sur le web compte dans l'app et inversement — le premier
// résultat d'un jour fait foi des deux côtés.
//
// Contrat serveur: rewamp_db/docs/api_reference.md § « Blind test ».
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'quiz_core.dart';
import 'rewamp_db.dart';
import 'user_settings.dart';

/// Vrai pendant une partie: rien ne doit trahir la réponse (bandeau de
/// téléchargement, lecteur) — voir quiz_playback.dart.
final ValueNotifier<bool> quizActive = ValueNotifier(false);

/// Une série du jour livrée par le serveur: questions SANS réponse.
class QuizServerDaily {
  final List<QuizQuestion> questions;
  final bool ranked;
  QuizServerDaily(this.questions, this.ranked);
}

/// Le verdict de `quiz_answer`.
class QuizVerdict {
  final bool correct, replay;
  final bool? ranked;

  /// Partie tenue HORS classement public (compte anonyme, mig serveur 318).
  final bool shadow;
  final String answer;
  final int points;
  final Map<String, dynamic>? fullItem;
  final ({int answered, int total, int correct, int points})? run;
  QuizVerdict(this.correct, this.replay, this.ranked, this.answer, this.points,
      this.fullItem, this.run,
      {this.shadow = false});
}

class QuizService extends ChangeNotifier {
  QuizService._();
  static final instance = QuizService._();

  static const _prefKey = 'quiz.v1', _stateKey = 'quiz';
  // Saison (quizcore.SEASON): 1 garde les clés d'origine, sinon `quiz.s<N>`.
  static const _scoreKey =
      kQuizSeason == 1 ? _stateKey : '$_stateKey.s$kQuizSeason';

  QuizResults _results = {};
  List<Map<String, dynamic>> _saved = [];
  bool _loaded = false;
  DateTime? _pulledAt;
  final Map<String, DateTime?> _serverAt = {};

  // ── Résultats ──────────────────────────────────────────────────────────────
  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_prefKey);
      if (raw != null) {
        final v = jsonDecode(raw);
        if (v is Map) {
          if ((v['season'] ?? 1) == kQuizSeason && v['r'] is Map) {
            _results = _resultsFrom(v['r']);
          }
          if (v['saved'] is List) {
            _saved = [
              for (final x in v['saved'] as List)
                if (x is Map) Map<String, dynamic>.from(x)
            ];
          }
        }
      }
    } catch (_) {/* préférence illisible: on repart de zéro */}
    notifyListeners();
  }

  static QuizResults _resultsFrom(Object? m) => {
        if (m is Map)
          for (final e in m.entries)
            if (e.value is Map)
              '${e.key}': Map<String, dynamic>.from(e.value as Map),
      };

  Future<void> _saveLocal() async {
    try {
      (await SharedPreferences.getInstance()).setString(
          _prefKey,
          jsonEncode(
              {'v': 1, 'season': kQuizSeason, 'r': _results, 'saved': _saved}));
    } catch (_) {}
  }

  QuizResults get results => _results;
  Map<String, dynamic>? resultOf(String series, String day) =>
      _results['$series|$day'];

  /// Séries du jour pas encore jouées aujourd'hui.
  int todayLeft() {
    final d = quizDayOf();
    return kQuizSeriesOrder.where((s) => resultOf(s, d) == null).length;
  }

  // ── Quiz enregistrés (`h` = `custom/<graine>?<critères>`: le quiz EXACT) ──
  /// Sans les supprimés, du plus récent au plus ancien.
  List<Map<String, dynamic>> get savedList => [
        for (final x in _saved)
          if (x['del'] == null || x['del'] == 0) x
      ];

  /// Ajoute, renomme ou SUPPRIME (`del: 1`, pour que la suppression gagne aussi
  /// sur les autres appareils), puis pousse au compte.
  Future<void> putSaved(String h, String name, {bool delete = false}) async {
    await load();
    _saved = quizMergeSaved(_saved, [
      {
        'h': h,
        'name': name,
        'at': DateTime.now().millisecondsSinceEpoch,
        if (delete) 'del': 1
      },
    ]);
    await _saveLocal();
    notifyListeners();
    unawaited(sync(force: true));
  }

  Map<String, dynamic>? savedOf(String h) {
    for (final x in savedList) {
      if (x['h'] == h) return x;
    }
    return null;
  }

  /// Le PREMIER résultat d'un jour fait foi: rejouer est un entraînement.
  Future<bool> record(String series, String day,
      {required int p,
      required int c,
      required int n,
      required String g}) async {
    if (resultOf(series, day) != null) return false;
    _results['$series|$day'] = {
      'p': p,
      'c': c,
      'n': n,
      'g': g,
      'at': DateTime.now().millisecondsSinceEpoch
    };
    await _saveLocal();
    _boards.clear();
    notifyListeners();
    unawaited(sync(force: true));
    return true;
  }

  // CHANGEMENT DE COMPTE. Se connecter par e-mail REMPLACE le jeton: il
  // désigne un autre compte que l'anonyme d'avant. Sans ceci, la synchro
  // tirée il y a moins de deux minutes n'était pas refaite, ses estampilles
  // `updated_at` étaient celles de l'ancien compte, et le classement gardé une
  // minute restait celui de l'anonyme — les scores du compte n'arrivaient pas
  // « tout de suite ».
  String? _tokenSeen;
  bool _watching = false;

  /// Monte à chaque changement de compte: un écran qui affiche un classement
  /// le compare pour savoir qu'il doit le redemander.
  int get accountSerial => _accountSerial;
  int _accountSerial = 0;

  void _watchAccount() {
    if (_watching) return;
    _watching = true;
    _tokenSeen = UserSettings.instance.authToken;
    UserSettings.instance.addListener(_onSettings);
  }

  void _onSettings() {
    final t = UserSettings.instance.authToken;
    if (t == _tokenSeen) return;
    _tokenSeen = t;
    _pulledAt = null;
    _serverAt.clear();
    _boards.clear();
    _compares.clear();
    _quizPublic = null;
    _quizPublicRead = false;
    _accountSerial++;
    notifyListeners();
    unawaited(sync(force: true));
  }

  /// Compte: on tire, on fusionne, on repousse ce qui manque là-bas — même
  /// format que le web (quizcore.packYear).
  Future<void> sync({bool force = false}) async {
    if (!UserSettings.instance.hasAuthToken) return;
    _watchAccount();
    final now = DateTime.now();
    if (!force &&
        _pulledAt != null &&
        now.difference(_pulledAt!) < const Duration(minutes: 2)) {
      return;
    }
    _pulledAt = now;
    try {
      await load();
      final years = [
        for (var y = int.parse(kQuizEpoch.substring(0, 4)); y <= now.year; y++)
          y
      ];
      final keys = [_stateKey, for (final y in years) '$_scoreKey.$y'];
      final rows = await RewampDb.getUserState(keys: keys);
      for (final k in keys) {
        _serverAt[k] = rows[k]?.$2;
      }
      final base = rows[_stateKey]?.$1;
      var remote = kQuizSeason == 1 && base is Map && base['r'] is Map
          ? _resultsFrom(base['r'])
          : <String, Map<String, dynamic>>{};
      final remoteYear = <int, QuizResults>{};
      for (final y in years) {
        remoteYear[y] = quizUnpackYear(rows['$_scoreKey.$y']?.$1, y);
        remote = quizMergeResults(remote, remoteYear[y]!);
      }
      final remoteSaved = base is Map && base['saved'] is List
          ? [
              for (final x in base['saved'] as List)
                if (x is Map) Map<String, dynamic>.from(x)
            ]
          : <Map<String, dynamic>>[];
      final merged = quizMergeResults(remote, _results),
          mergedSaved = quizMergeSaved(remoteSaved, _saved);
      final changed = jsonEncode(merged) != jsonEncode(_results) ||
          jsonEncode(mergedSaved) != jsonEncode(_saved);
      _results = merged;
      _saved = mergedSaved;
      if (changed) {
        await _saveLocal();
        notifyListeners();
      }
      Future<void> put(String k, Object value) async {
        final conflict = await RewampDb.setUserState(k, value,
            ifUnmodifiedSince: _serverAt[k]);
        if (conflict != null) {
          _pulledAt = null; // un autre appareil a écrit: on refusionnera
        }
      }

      for (final y in years) {
        final mine = merged.keys.where(
            (k) => k.split('|').elementAtOrNull(1)?.startsWith('$y-') ?? false);
        if (mine.any((k) => !remoteYear[y]!.containsKey(k))) {
          await put('$_scoreKey.$y', quizPackYear(merged, y));
        }
      }
      if (jsonEncode(mergedSaved) != jsonEncode(remoteSaved)) {
        await put(_stateKey, {'v': 1, 'saved': mergedSaved});
      }
    } catch (e) {
      debugPrint(
          '[quiz] sync: $e'); // hors ligne: tout reste ici, repoussé plus tard
    }
  }

  // ── Serveur ────────────────────────────────────────────────────────────────
  bool _lacksDaily = false, _lacksBoard = false;
  bool get boardMissing => _lacksBoard;
  static bool _lacks(Object e) =>
      e is RewampRpcException && (e.statusCode == 404 || e.code == 'PGRST202');
  static Object? _first(Object? v) =>
      v is List ? (v.isEmpty ? null : v.first) : v;

  /// La série d'un jour, générée et JUGÉE par le serveur. null: tirage local.
  Future<QuizServerDaily?> serverDaily(String series, String day) async {
    if (_lacksDaily) return null;
    try {
      final v = _first(await RewampDb.rpcJson(
          'quiz_daily', {'p_series': series, 'p_day': day}));
      final qs = v is Map ? v['questions'] : null;
      if (qs is! List || qs.length < 3) return null;
      final out = <QuizQuestion>[];
      for (var i = 0; i < qs.length; i++) {
        final q = QuizQuestion.fromServer(qs[i], i);
        if (q == null) return null;
        out.add(q);
      }
      return QuizServerDaily(out, (v as Map)['ranked'] == true);
    } catch (e) {
      if (_lacks(e)) _lacksDaily = true;
      return null;
    }
  }

  /// Verdict d'une réponse (`choice` null = temps écoulé). Lève sur erreur réseau.
  Future<QuizVerdict?> answer(String series, String day, int idx,
      String? choice, double seconds, int limit) async {
    final v = _first(await RewampDb.rpcJson('quiz_answer', {
      'p_series': series,
      'p_day': day,
      'p_idx': idx,
      'p_choice': choice,
      'p_seconds': double.parse(seconds.clamp(0, limit).toStringAsFixed(2)),
    }));
    if (v is! Map) return null;
    final run = v['run'];
    int i(Object? x) => (x as num?)?.toInt() ?? 0;
    final q = v['question'];
    return QuizVerdict(
      v['correct'] == true,
      v['replay'] == true,
      v['ranked'] is bool ? v['ranked'] as bool : null,
      '${v['answer'] ?? ''}',
      i(v['points']),
      q is Map && q['item'] is Map
          ? Map<String, dynamic>.from(q['item'] as Map)
          : null,
      run is Map
          ? (
              answered: i(run['answered']),
              total: i(run['total']),
              correct: i(run['correct']),
              points: i(run['points'])
            )
          : null,
      shadow: v['shadow'] == true,
    );
  }

  // Classements: 'day' (+ jour), 'week', 'all'; `series` vide = toutes.
  final Map<String, ({DateTime at, Map<String, dynamic>? v})> _boards = {};
  Map<String, dynamic>? boardCached(String kind, String day,
          [String series = '']) =>
      _boards[_boardKey(kind, day, series)]?.v;
  bool boardKnown(String kind, String day, [String series = '']) =>
      _boards.containsKey(_boardKey(kind, day, series));
  static String _boardKey(String kind, String day, String series) =>
      '${kind == 'day' ? 'day|$day' : kind}|$series';

  Future<Map<String, dynamic>?> board(String kind, String day,
      [String series = '', bool fresh = false]) async {
    if (_lacksBoard) return null;
    _watchAccount();
    final key = _boardKey(kind, day, series), hit = _boards[key];
    if (!fresh &&
        hit != null &&
        DateTime.now().difference(hit.at) < const Duration(minutes: 1)) {
      return hit.v;
    }
    final body = <String, dynamic>{
      if (kind == 'day') 'p_day': day,
      if (kind == 'week') 'p_since': quizAddDays(quizDayOf(), -6),
      if (series.isNotEmpty) 'p_series': series,
      // Autant de joueurs que le serveur en rend: la liste a une hauteur
      // bornée et défile.
      'p_limit': 50,
    };
    Map<String, dynamic>? v;
    try {
      final r = _first(await RewampDb.rpcJson('quiz_board', body));
      if (r is Map) v = Map<String, dynamic>.from(r);
    } catch (e) {
      if (_lacks(e)) _lacksBoard = true;
    }
    _boards[key] = (at: DateTime.now(), v: v);
    notifyListeners();
    return v;
  }

  // ── Comparaison avec un autre joueur (docs/quiz_compare_proposal.md) ──────
  // Un joueur se désigne par le `pid` opaque d'une ligne du classement. Une
  // ligne sans `pid` ne se compare pas: joueur qui a retiré ses statistiques,
  // notre propre ligne, compte anonyme. Réciprocité: qui a retiré les siennes
  // ne compare personne, et un appel sans compte rend null.
  final Map<String, ({DateTime at, Map<String, dynamic> v})> _compares = {};
  bool _lacksCompare = false;
  bool get compareMissing => _lacksCompare;

  /// La comparaison, ou null (joueur retiré, inconnu, rien dans la période,
  /// pas de compte). Gardée une minute: un joueur peut se retirer à tout moment.
  /// Lève sur une erreur réseau.
  Future<Map<String, dynamic>?> compare(String pid, {String? since}) async {
    if (_lacksCompare) return null;
    _watchAccount();
    final key = '$pid|${since ?? ''}', hit = _compares[key];
    if (hit != null && DateTime.now().difference(hit.at) < const Duration(minutes: 1)) {
      return hit.v;
    }
    try {
      final r = _first(await RewampDb.rpcJson('quiz_compare', {
        'p_pid': pid,
        if (since != null) 'p_since': since,
      }));
      if (r is! Map) return null;
      final v = Map<String, dynamic>.from(r);
      _compares[key] = (at: DateTime.now(), v: v);
      return v;
    } catch (e) {
      if (_lacks(e)) {
        _lacksCompare = true;
        return null;
      }
      rethrow;
    }
  }

  /// « Mes statistiques de blind test sont visibles » (`get_account().quiz_public`,
  /// défaut vrai): un réglage du COMPTE, relu à chaque changement de compte.
  /// null = pas encore lu, compte anonyme, ou serveur qui ne le connaît pas.
  bool? get quizPublic => _quizPublic;
  bool? _quizPublic;
  bool _quizPublicRead = false;

  Future<void> loadQuizPublic() async {
    _watchAccount();
    if (_quizPublicRead || !UserSettings.instance.hasAuthToken) return;
    _quizPublicRead = true;
    try {
      final r = _first(await RewampDb.rpcJson('get_account', const {}));
      final v = r is Map ? r['quiz_public'] : null;
      // Sans e-mail, personne ne peut nous comparer: le réglage n'a pas lieu d'être.
      final anon = r is Map && ((r['email'] as String?) ?? '').isEmpty;
      _quizPublic = v is bool && !anon ? v : null;
      notifyListeners();
    } catch (_) {
      _quizPublicRead = false; // réessayé au prochain affichage
    }
  }

  /// Écrit le réglage; le serveur rend la valeur retenue. Le classement est
  /// redemandé: la réciprocité change les lignes qu'on peut toucher.
  Future<bool> setQuizPublic(bool on) async {
    try {
      final r = _first(await RewampDb.rpcJson('quiz_set_public', {'p_public': on}));
      if (r is Map && r['quiz_public'] is bool) _quizPublic = r['quiz_public'] as bool;
      _boards.clear();
      _compares.clear();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Viviers (palmarès de tous les temps d'une série), gardés pour la session ─
  final Map<String, Future<List<QuizRow>>> _pools = {};
  Future<List<QuizRow>> pool(String series) => _pools.putIfAbsent(series, () {
        final req = quizPoolRequest(series);
        final f = RewampDb.rpcJson(req.fn, req.body).then((rows) => [
              if (rows is List)
                for (final r in rows)
                  if (r is Map) req.map(Map<String, dynamic>.from(r)),
            ]);
        f.catchError((_) {
          _pools.remove(series);
          return <QuizRow>[];
        });
        return f;
      });

  // ── Quiz sur mesure: vivier et listes du formulaire (webapp/quiz.js) ─────────
  final Map<String, Future<List<QuizRow>>> _albumRows = {};
  Future<List<QuizRow>> _albumTracks(String id) =>
      _albumRows.putIfAbsent(id, () {
        final f = RewampDb.rpcJson('get_album_tracks', {
          'p_album_id': id,
          'sort_by': 'track',
          'lim': 500,
          'from_offset': 0
        }).then((v) => [
              if (v is List)
                for (final r in v)
                  if (r is Map) Map<String, dynamic>.from(r)
            ]);
        f.catchError((_) {
          _albumRows.remove(id);
          return <QuizRow>[];
        });
        return f;
      });

  static Future<List<T>> _inBatches<T>(List<Future<T> Function()> jobs,
      [int size = 4]) async {
    final out = <T>[];
    for (var i = 0; i < jobs.length; i += size) {
      out.addAll(await Future.wait(jobs.skip(i).take(size).map((f) => f())));
    }
    return out;
  }

  /// Le vivier d'un quiz sur mesure (OU dans une liste, ET entre les listes,
  /// albums choisis AJOUTÉS). `count`: seulement le total — un majorant, un
  /// morceau commun à deux listes y compte deux fois.
  Future<({List<QuizRow> items, int total, bool tooMany})> customPool(
      QuizCriteria c,
      {bool count = false}) async {
    final plan = quizCriteriaPlan(c);
    if (plan.tooMany) return (items: <QuizRow>[], total: 0, tooMany: true);
    final lists = await _inBatches<List<QuizRow>>([
      for (final x in plan.combos)
        () => _memo('browse_music', {...plan.base, ...x, if (count) 'lim': 1})
            .then((v) => [
                  if (v is List)
                    for (final r in v)
                      if (r is Map) Map<String, dynamic>.from(r)
                ]),
    ]);
    final albums = await _inBatches<List<QuizRow>>([
      for (final id in plan.albums)
        () => _albumTracks(id)
            .then((rows) => rows
                .where((r) =>
                    '${r['song_id'] ?? ''}'.isNotEmpty &&
                    quizAlbumRowPasses(r, c))
                .toList())
            .catchError((_) => <QuizRow>[]),
    ]);
    int totalOf(List<QuizRow> l) =>
        l.isEmpty ? 0 : ((l.first['total_count'] as num?)?.toInt() ?? 0);
    final total = lists.fold<int>(0, (a, l) => a + totalOf(l)) +
        albums.fold<int>(0, (a, l) => a + l.length);
    return (
      items: count
          ? <QuizRow>[]
          : quizMergeRanked([...lists, ...albums]).map(quizSongItem).toList(),
      total: total,
      tooMany: false,
    );
  }

  // Réponses déjà demandées (retour arrière, même texte): l'API est bornée à
  // 60 requêtes par minute. Une erreur n'est pas gardée.
  final Map<String, Future<dynamic>> _rpcMemo = {};
  Future<dynamic> _memo(String name, Map<String, dynamic> body) {
    final k = name + jsonEncode(body);
    final hit = _rpcMemo[k];
    if (hit != null) return hit;
    if (_rpcMemo.length > 300) _rpcMemo.remove(_rpcMemo.keys.first);
    final f = RewampDb.rpcJson(name, body);
    _rpcMemo[k] = f;
    f.catchError((_) {
      _rpcMemo.remove(k);
      return null;
    });
    return f;
  }

  /// La portée des AUTRES critères, pour une liste (`except` = son champ):
  /// chaque liste ne propose que ce qui existe sous ce qui est déjà posé.
  /// Une liste à PLUSIEURS valeurs est un OU que `tags[]` (un ET) ne sait pas
  /// dire: elle ne restreint pas.
  static ({
    Map<String, dynamic> base,
    Map<String, dynamic> tags,
    String? artistId,
    List<String> artistNames
  }) scopeOf(QuizCriteria cur, String except) {
    final base = Map<String, dynamic>.from(quizCriteriaPlan(cur).base)
      ..removeWhere(
          (k, _) => k == 'sort_by' || k == 'lim' || k == 'from_offset');
    if (except == 'platforms') {
      base
        ..remove('platform_name')
        ..remove('p_platforms');
    }
    final tags = <String>[], cats = <String>{};
    for (final d in kQuizListDims) {
      final v = cur.lists[d.$2] ?? const [];
      if (d.$2 != except && v.length == 1) {
        tags.add(v.first);
        cats.add(d.$3);
      }
    }
    final artists = except == 'artists' ? const <QuizEntity>[] : cur.artists;
    return (
      base: base,
      tags: tags.isEmpty
          ? <String, dynamic>{}
          : {'tags': tags, 'tag_categories': cats.toList()},
      artistId: artists.length == 1 ? artists.first.id : null,
      artistNames: [
        for (final a in artists)
          if (a.name.isNotEmpty) a.name.toLowerCase()
      ],
    );
  }

  static Map<String, dynamic> _only(
          Map<String, dynamic> o, List<String> keys) =>
      {
        for (final e in o.entries)
          if (keys.contains(e.key)) e.key: e.value,
      };

  static List<Map<String, dynamic>> _rows(Object? v) => [
        if (v is List)
          for (final r in v)
            if (r is Map) Map<String, dynamic>.from(r)
      ];

  /// Exact d'abord, flou en repli s'il ne trouve rien (le flou rate les chaînes courtes).
  Future<List<Map<String, dynamic>>> _exactThenFuzzy(
      String name, Map<String, dynamic> body, String q,
      [bool Function(Map<String, dynamic>)? keep]) async {
    List<Map<String, dynamic>> pass(Object? v) =>
        _rows(v).where(keep ?? (_) => true).toList();
    final rows = pass(await _memo(name, {...body, 'q': q, 'fuzzy': false}));
    return rows.isNotEmpty || q.isEmpty
        ? rows
        : pass(await _memo(name, {...body, 'q': q, 'fuzzy': true}));
  }

  bool _lacksTagScope = false;

  /// Une suggestion: `id` pour un artiste / album, le NOM pour un tag.
  /// `lim`: 8-10 pour les suggestions, 50 pour « Entrée = tout ajouter ».
  Future<List<({String? id, String name, String hint})>> pickerSearch(
      String field, String q, QuizCriteria cur,
      {int? lim}) async {
    final sc = scopeOf(cur, field);
    if (field == 'artists') {
      final n = lim ?? 8;
      final rows = await _exactThenFuzzy(
          'search_artists',
          {
            'lim': n,
            'from_offset': 0,
            ..._only(sc.base, [
              'p_collections',
              'platform_name',
              'p_platforms',
              'year_min',
              'year_max'
            ]),
            ...sc.tags,
          },
          q);
      return [
        for (final a in rows.take(n))
          (
            id: '${a['artist_id'] ?? ''}',
            name: '${a['name'] ?? ''}',
            hint: '${a['song_count'] ?? ''}'
          ),
      ];
    }
    if (field == 'albums') {
      final n = lim ?? 8;
      // search_albums n'a pas de filtre d'artiste: les crédits de chaque album sont lus ici.
      bool byArtist(Map<String, dynamic> r) =>
          sc.artistNames.isEmpty ||
          (r['artist_names'] is List &&
              (r['artist_names'] as List)
                  .any((x) => sc.artistNames.contains('$x'.toLowerCase())));
      final rows = await _exactThenFuzzy(
          'search_albums',
          {
            'lim': sc.artistNames.isEmpty ? n : (n > 100 ? n : 100),
            'from_offset': 0,
            ..._only(sc.base,
                ['p_collections', 'platform_name', 'p_platforms', 'p_podium']),
            ...sc.tags,
          },
          q,
          byArtist);
      return [
        for (final a in rows.take(n))
          (
            id: '${a['album_id'] ?? ''}',
            name: '${a['album'] ?? ''}',
            hint: '${a['platform'] ?? ''}'
          ),
      ];
    }
    final cat = kQuizListDims.firstWhere((d) => d.$2 == field).$3;
    final n = lim ?? 10;
    // list_tags n'a pas toujours de portée (docs/quiz_scoped_tags_proposal.md):
    // refusée (paramètre inconnu) ⇒ liste globale, et on ne redemande plus.
    final scope = {
      ..._only(sc.base, [
        'p_collections',
        'platform_name',
        'p_platforms',
        'year_min',
        'year_max',
        'p_podium'
      ]),
      ...sc.tags,
      if (sc.artistId != null) 'p_artist_id': sc.artistId,
    };
    Object? rows;
    if (!_lacksTagScope && scope.isNotEmpty) {
      try {
        rows = await _memo('list_tags', {
          'category': cat,
          'q': q,
          'by_usage': true,
          'lim': n,
          'from_offset': 0,
          ...scope
        });
      } on RewampRpcException catch (e) {
        if (!_lacks(e) && e.statusCode != 400) rethrow;
        _lacksTagScope = true;
      }
    }
    rows ??= await _memo('list_tags', {
      'category': cat,
      'q': q,
      'by_usage': true,
      'lim': n,
      'from_offset': 0
    });
    return [
      for (final x in _rows(rows))
        (
          id: null,
          name: '${x['name'] ?? ''}',
          hint: '${x['usage_count'] ?? ''}'
        )
    ];
  }

  /// Les plateformes possibles sous les AUTRES critères, par ordre alphabétique.
  Future<List<String>> platformsFor(QuizCriteria cur) async {
    final sc = scopeOf(cur, 'platforms');
    final rows = _rows(await _memo('search_facets', {
      'q': '',
      'fuzzy': false,
      'p_grain': 'song',
      ...sc.base,
      ...sc.tags,
      if (sc.artistId != null) 'p_artist_id': sc.artistId,
    }));
    final out = [
      for (final r in rows)
        if (r['facet_kind'] == 'platform' && r['value'] != null) '${r['value']}'
    ];
    out.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return out;
  }
}
