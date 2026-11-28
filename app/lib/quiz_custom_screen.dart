// Blind test — le formulaire du quiz SUR MESURE (webapp/quiz.js customPage).
//
// Les critères sont ceux du web, au paramètre près (QuizCriteria, quiz_core):
// séries ou collections, plateformes, sept listes à recherche (artistes,
// albums, groupes, parties, puces, éditeurs, genres de jeu: OU dans une liste, ET entre les
// listes, quizCriteriaPlan), années, podium, types de question, longueur,
// plafond de téléchargement. Chaque liste ne propose que ce qui existe sous
// les AUTRES critères déjà posés (QuizService.scopeOf). Le compte de morceaux
// se recalcule une fois le geste posé (500 ms), comme sur le web: l'API est
// bornée à 60 requêtes par minute.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'l10n.dart';
import 'player_controller.dart';
import 'quiz_core.dart';
import 'quiz_screen.dart';
import 'quiz_service.dart';
import 'rewamp_db.dart';

/// Les sept listes à recherche, dans l'ordre du web: (champ, longueur minimale
/// du texte avant de chercher — 0 = suggestions dès le focus).
const _kPickers = [('artists', 2), ('albums', 2), ('groups', 2), ('parties', 2), ('chips', 0), ('publishers', 2), ('genres', 0)];

int _maxPicksOf(String field) => field == 'albums' ? kQuizMaxAlbums : kQuizMaxPicks;

class QuizCustomScreen extends StatefulWidget {
  final PlayerController controller;

  /// Critères repris (« Modifier les critères »); null = formulaire vierge.
  final QuizCriteria? initial;
  const QuizCustomScreen({super.key, required this.controller, this.initial});

  @override
  State<QuizCustomScreen> createState() => _QuizCustomScreenState();
}

class _QuizCustomScreenState extends State<QuizCustomScreen> {
  final svc = QuizService.instance;
  late QuizCriteria c = _copy(widget.initial ?? QuizCriteria());

  // Sélection des listes: artistes / albums = {id, nom}; tags = noms.
  final Map<String, List<QuizEntity>> _ents = {'artists': [], 'albums': []};

  List<Collection>? _collections;
  List<String>? _platforms;
  final _pfQ = TextEditingController();
  final _y0 = TextEditingController(), _y1 = TextEditingController();

  // Compte
  int _seq = 0;
  Timer? _debounce;
  String _count = '';
  Color? _countColor;

  static QuizCriteria _copy(QuizCriteria x) => QuizCriteria(
        series: [...x.series],
        cols: [...x.cols],
        platforms: [...x.platforms],
        kinds: [...x.kinds],
        y0: x.y0,
        y1: x.y1,
        podium: x.podium,
        artists: [...x.artists],
        albums: [...x.albums],
        n: x.n,
        d: x.d,
        mb: x.mb,
        lists: {for (final d in kQuizListDims) d.$2: [...(x.lists[d.$2] ?? const <String>[])]},
      );

  @override
  void initState() {
    super.initState();
    _ents['artists'] = [...c.artists];
    _ents['albums'] = [...c.albums];
    if (c.y0 != null) _y0.text = '${c.y0}';
    if (c.y1 != null) _y1.text = '${c.y1}';
    _pfQ.addListener(() => setState(() {}));
    RewampDb.fetchCollections().then((l) {
      if (!mounted) return;
      l.sort((a, b) => b.filesCount.compareTo(a.filesCount));
      setState(() => _collections = l);
    }).catchError((_) {});
    _refresh();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _pfQ.dispose();
    _y0.dispose();
    _y1.dispose();
    super.dispose();
  }

  /// Les critères tels qu'affichés (années lues dans leurs champs).
  QuizCriteria _read() {
    int? year(String v) {
      final n = int.tryParse(v.trim());
      return n != null && n >= 1970 && n <= 2100 ? n : null;
    }

    c
      ..y0 = year(_y0.text)
      ..y1 = year(_y1.text)
      ..artists = [..._ents['artists']!]
      ..albums = [..._ents['albums']!];
    return c;
  }

  void _changed() {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _refresh);
  }

  Future<void> _refresh() async {
    final cur = _read(), mine = ++_seq, l = context.l10n;
    setState(() {
      _count = l.quizCounting;
      _countColor = null;
    });
    unawaited(svc.platformsFor(cur).then((p) {
      if (mounted && mine == _seq) setState(() => _platforms = p);
    }).catchError((_) {}));
    try {
      final r = await svc.customPool(cur, count: true);
      if (!mounted || mine != _seq) return;
      // Profondeur: il faut de quoi tirer les extraits ET leurs trois leurres.
      final thin = r.total < cur.n * 4;
      setState(() {
        _countColor = r.tooMany || r.total < 8
            ? const Color(0xFFE5484D)
            : thin
                ? const Color(0xFFFFB020)
                : const Color(0xFF34C759);
        _count = r.tooMany
            ? l.quizTooMany
            : r.total < 8
                ? l.quizTooNarrow(r.total)
                : thin
                    ? l.quizPoolThin(r.total)
                    : l.quizPoolSize(r.total);
      });
    } catch (_) {
      if (mounted && mine == _seq) setState(() => _count = '');
    }
  }

  void _snack(String text) =>
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

  void _create() {
    final cur = _read();
    if (quizCriteriaPlan(cur).tooMany) return _snack(context.l10n.quizTooMany);
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => QuizGameScreen(controller: widget.controller, series: 'custom', custom: _copy(cur), seed: quizNewSeed()),
    ));
  }

  // ── Construction ───────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    Widget section(String title, List<Widget> children, {String? hint}) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            ...children,
            if (hint != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(hint, style: small)),
          ]),
        );
    FilterChip chip(String label, bool on, ValueChanged<bool> f, {bool enabled = true}) =>
        FilterChip(label: Text(label), selected: on, onSelected: enabled || on ? f : null);
    String seriesName(String s) => switch (s) {
          'games' => l.quizSeriesGames,
          'scene' => l.quizSeriesScene,
          'micro8' => l.quizSeriesMicro8,
          _ => l.quizSeriesMicro16,
        };
    String kindName(String k) => switch (k) {
          'album' => l.quizKindNameAlbum,
          'artist' => l.quizKindNameArtist,
          'title' => l.quizKindNameTitle,
          _ => l.quizKindNameProduction,
        };

    return Scaffold(
      appBar: AppBar(title: Text(l.quizCustom)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              section(l.quizFSeries, [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final s in kQuizSeriesOrder)
                    chip(seriesName(s), c.series.contains(s), (v) {
                      v ? c.series.add(s) : c.series.remove(s);
                      _changed();
                    }),
                ]),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  initiallyExpanded: c.cols.isNotEmpty,
                  title: Text(l.quizFCollections, style: theme.textTheme.bodyMedium),
                  children: [
                    if (_collections == null)
                      const Padding(padding: EdgeInsets.all(8), child: LinearProgressIndicator())
                    else
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        for (final x in _collections!)
                          chip(x.name, c.cols.contains(x.slug), (v) {
                            v ? c.cols.add(x.slug) : c.cols.remove(x.slug);
                            _changed();
                          }),
                      ]),
                  ],
                ),
              ], hint: l.quizFSeriesHint),
              section(l.quizFPlatform, _platformBox(l), hint: l.quizAnyPlatform),
              for (final p in _kPickers) _Picker(field: p.$1, minLen: p.$2, host: this),
              Padding(padding: const EdgeInsets.only(bottom: 16), child: Text(l.quizPickHint, style: small)),
              section(l.quizFYears, [
                Row(children: [
                  Expanded(child: _yearField(_y0, '1980')),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('–')),
                  Expanded(child: _yearField(_y1, '2026')),
                ]),
              ]),
              section(l.quizFPodium, [
                Wrap(children: [
                  chip(l.quizPodiumOnly, c.podium, (v) {
                    c.podium = v;
                    _changed();
                  }),
                ]),
              ]),
              section(l.quizFKinds, [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final k in kQuizKinds)
                    chip(kindName(k), c.kinds.contains(k), (v) {
                      // Au moins un type: décocher le dernier ne fait rien.
                      if (!v && c.kinds.length <= 1) return;
                      v ? c.kinds.add(k) : c.kinds.remove(k);
                      c.kinds = [for (final x in kQuizKinds) if (c.kinds.contains(x)) x];
                      _changed();
                    }),
                ]),
              ]),
              section(l.quizFLength, [
                Wrap(spacing: 16, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  DropdownButton<int>(
                    value: c.n,
                    items: [for (final v in kQuizRoundChoices) DropdownMenuItem(value: v, child: Text(l.quizNClips(v)))],
                    onChanged: (v) {
                      if (v == null) return;
                      c.n = v;
                      _changed();
                    },
                  ),
                  DropdownButton<int>(
                    value: c.d,
                    items: [for (final v in kQuizListenChoices) DropdownMenuItem(value: v, child: Text('$v s'))],
                    onChanged: (v) {
                      if (v == null) return;
                      c.d = v;
                      setState(() {});
                    },
                  ),
                ]),
              ]),
              section(l.quizFSize, [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DropdownButton<int>(
                    value: c.mb,
                    items: [
                      for (final v in kQuizSizeChoices) DropdownMenuItem(value: v, child: Text(v > 0 ? l.quizSizeMax(v) : l.quizSizeNoLimit)),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      c.mb = v;
                      setState(() {});
                    },
                  ),
                ),
              ], hint: l.quizFSizeHint),
              if (_count.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_count, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: _countColor)),
                ),
              Center(
                child: FilledButton.icon(onPressed: _create, icon: const Icon(Icons.play_arrow), label: Text(l.quizCreate)),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _yearField(TextEditingController t, String hint) => TextField(
        controller: t,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
        decoration: InputDecoration(hintText: hint, isDense: true),
        onChanged: (_) => _changed(),
      );

  /// Plateformes: cases (plusieurs = OU), alphabétiques, filtrées par le champ
  /// (sans accents ni casse); les cochées EN TÊTE; au plafond, les autres se
  /// grisent. Entrée coche toutes celles trouvées (au plafond près).
  List<Widget> _platformBox(AppLocalizations l) {
    final on = c.platforms.toSet(), q = quizFold(_pfQ.text.trim());
    final all = _platforms ?? const <String>[];
    final rest = [for (final v in all) if (!on.contains(v) && (q.isEmpty || quizFold(v).contains(q))) v];
    final full = on.length >= kQuizMaxPicks;
    final sorted = [...on]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [
      TextField(
        controller: _pfQ,
        decoration: InputDecoration(hintText: l.quizPickSearch, isDense: true, prefixIcon: const Icon(Icons.search, size: 18)),
        onSubmitted: (_) {
          if (q.isEmpty) return;
          final room = (kQuizMaxPicks - on.length).clamp(0, kQuizMaxPicks), add = rest.take(room).toList();
          c.platforms.addAll(add);
          if (add.isNotEmpty) _snack(l.quizPickAdded(add.length));
          if (rest.length > room) _snack(l.quizPickCapped(kQuizMaxPicks));
          _changed();
        },
      ),
      const SizedBox(height: 6),
      ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 180),
        child: SingleChildScrollView(
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            for (final v in [...sorted, ...rest])
              FilterChip(
                label: Text(v),
                selected: on.contains(v),
                onSelected: on.contains(v) || !full
                    ? (x) {
                        x ? c.platforms.add(v) : c.platforms.remove(v);
                        _changed();
                      }
                    : null,
              ),
          ]),
        ),
      ),
    ];
  }
}

/// Une liste à recherche: les choisis (✕ pour retirer), le champ, les
/// suggestions. Une requête par frappe POSÉE (350 ms); Entrée ajoute TOUT ce
/// qui correspond (50 au plus, au plafond de la liste près).
class _Picker extends StatefulWidget {
  final String field;
  final int minLen;
  final _QuizCustomScreenState host;
  const _Picker({required this.field, required this.minLen, required this.host});
  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  final _q = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seq = 0;
  List<({String? id, String name, String hint})>? _found;

  String get field => widget.field;
  _QuizCustomScreenState get host => widget.host;
  bool get _isEntity => field == 'artists' || field == 'albums';
  List<String> get _names => host.c.lists[field] ??= <String>[];
  int get _count => _isEntity ? host._ents[field]!.length : _names.length;
  Set<String> get _have => _isEntity ? {for (final e in host._ents[field]!) e.id} : _names.toSet();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus && widget.minLen == 0 && _found == null) _look();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _q.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _label(AppLocalizations l) => switch (field) {
        'artists' => l.quizPickArtists,
        'albums' => l.quizPickAlbums,
        'groups' => l.quizPickGroups,
        'parties' => l.quizPickParties,
        'chips' => l.quizPickChips,
        'genres' => l.quizPickGenres,
        _ => l.quizPickPublishers,
      };

  bool _isNew(({String? id, String name, String hint}) x) => x.name.isNotEmpty && !_have.contains(x.id ?? x.name);

  Future<void> _look() async {
    final q = _q.text.trim(), mine = ++_seq;
    if (q.length < widget.minLen) {
      setState(() => _found = null);
      return;
    }
    List<({String? id, String name, String hint})> found;
    try {
      found = await host.svc.pickerSearch(field, q, host._read());
    } catch (_) {
      found = const [];
    }
    if (!mounted || mine != _seq) return;
    setState(() => _found = found.where(_isNew).toList());
  }

  void _add(({String? id, String name, String hint}) x) {
    if (_count >= _maxPicksOf(field)) return;
    if (_isEntity) {
      host._ents[field]!.add((id: x.id!, name: x.name));
    } else {
      _names.add(x.name);
    }
  }

  Future<void> _addAll() async {
    final l = context.l10n, q = _q.text.trim(), mine = ++_seq;
    _timer?.cancel();
    if (q.length < (widget.minLen > 1 ? widget.minLen : 1)) return;
    List<({String? id, String name, String hint})> all;
    try {
      all = await host.svc.pickerSearch(field, q, host._read(), lim: 50);
    } catch (_) {
      return;
    }
    if (!mounted || mine != _seq) return;
    final fresh = all.where(_isNew).toList(), cap = _maxPicksOf(field);
    if (fresh.isEmpty) {
      setState(() => _found = const []);
      return;
    }
    final add = fresh.take((cap - _count).clamp(0, cap)).toList();
    for (final x in add) {
      _add(x);
    }
    if (add.isNotEmpty) {
      _q.clear();
      setState(() => _found = null);
      host._changed();
    }
    final msg = [if (add.isNotEmpty) l.quizPickAdded(add.length), if (fresh.length > add.length) l.quizPickCapped(cap)].join(' · ');
    if (add.length > 1 || fresh.length > add.length) host._snack(msg);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final picked = _isEntity ? [for (final e in host._ents[field]!) e.name] : _names;
    final found = _found;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(_label(l), style: theme.textTheme.titleSmall),
        if (picked.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              for (var k = 0; k < picked.length; k++)
                InputChip(
                  label: Text(picked[k]),
                  onDeleted: () {
                    _isEntity ? host._ents[field]!.removeAt(k) : _names.removeAt(k);
                    host._changed();
                  },
                ),
            ]),
          ),
        TextField(
          controller: _q,
          focusNode: _focus,
          decoration: InputDecoration(hintText: l.quizPickSearch, isDense: true, prefixIcon: const Icon(Icons.search, size: 18)),
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            _timer?.cancel();
            _timer = Timer(const Duration(milliseconds: 350), _look);
          },
          onSubmitted: (_) {
            _addAll();
            _focus.requestFocus();
          },
        ),
        if (found != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: found.isEmpty
                ? Text(l.quizPickNone, style: theme.textTheme.bodySmall)
                : Wrap(spacing: 6, runSpacing: 6, children: [
                    for (final x in found)
                      ActionChip(
                        label: Text(x.hint.isEmpty ? x.name : '${x.name}  ·  ${x.hint}'),
                        onPressed: _count >= _maxPicksOf(field)
                            ? null
                            : () {
                                _add(x);
                                _q.clear();
                                setState(() => _found = null);
                                host._changed();
                              },
                      ),
                  ]),
          ),
      ]),
    );
  }
}
