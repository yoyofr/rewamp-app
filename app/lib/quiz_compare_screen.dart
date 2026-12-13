// Blind test: nos statistiques EN REGARD de celles d'un autre joueur
// (contrat serveur de comparaison; même écran que le panneau du web,
// webapp/quizcompare.js). Ouvert en touchant une ligne du classement.
//
// D'abord une COURBE: nous et l'autre joueur dans le temps, deux lignes sur
// un seul axe, une mesure à la fois (points par jour, réussite, cumul). Puis
// chaque mesure sur une ligne — notre valeur à gauche, la sienne à droite, la
// meilleure des deux en gras —, le face à face, et les mêmes mesures
// découpées par série, type de question et plateforme.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'l10n.dart';
import 'load_error.dart';
import 'quiz_core.dart';
import 'quiz_service.dart';
import 'shell_insets.dart';
import 'user_settings.dart';

/// Ce que la courbe peut montrer, UNE mesure à la fois (jamais deux échelles).
enum QuizCmpMetric { points, accuracy, cumul }

/// Les deux séries d'une mesure, jour par jour, du plus ancien au plus récent.
/// `null` = pas joué ce jour-là (la ligne s'interrompt), sauf pour le CUMUL,
/// qui garde sa valeur et part de zéro.
@visibleForTesting
({List<String> days, List<num?> me, List<num?> them}) quizCmpSeries(
    List<Map> byDay, QuizCmpMetric metric) {
  final rows = [...byDay]
    ..sort((a, b) => '${a['key']}'.compareTo('${b['key']}'));
  List<num?> side(String k) {
    num sum = 0;
    return [
      for (final r in rows)
        () {
          final s = r[k] is Map ? r[k] as Map : null;
          if (metric == QuizCmpMetric.cumul) {
            sum += (s?['points'] as num?) ?? 0;
            return sum;
          }
          if (s == null) return null;
          return metric == QuizCmpMetric.accuracy
              ? quizCmpPct(s)
              : ((s['points'] as num?) ?? 0);
        }(),
    ];
  }

  return (days: [for (final r in rows) '${r['key']}'], me: side('me'), them: side('them'));
}

/// Réussite en %, null sans question.
@visibleForTesting
int? quizCmpPct(Map? s) {
  final total = (s?['total'] as num?) ?? 0;
  if (total <= 0) return null;
  return (((s!['correct'] as num?) ?? 0) * 100 / total).round();
}

/// Un maximum d'axe « rond » au-dessus de [v] (1, 2, 2,5 ou 5 × 10ⁿ).
@visibleForTesting
double quizCmpNiceMax(num v) {
  if (v <= 0) return 1;
  final p = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
  final m = v / p;
  return (m <= 1 ? 1 : m <= 2 ? 2 : m <= 2.5 ? 2.5 : m <= 5 ? 5 : 10) * p;
}

/// Qui l'emporte: 1 = nous, -1 = l'autre, 0 = égalité ou un côté absent.
@visibleForTesting
int quizCmpWinner(num? a, num? b, {bool lowerIsBetter = false}) {
  if (a == null || b == null || a == b) return 0;
  return (a > b) != lowerIsBetter ? 1 : -1;
}

/// Les deux couleurs de la courbe: magenta (nous) et bleu (l'autre), validées
/// contre le fond de l'écran dans chaque thème (séparation pour les
/// daltoniens, contraste ≥ 3:1) — le thème sombre a SES valeurs.
({Color me, Color them}) _seriesColors(Brightness b) => b == Brightness.dark
    ? (me: const Color(0xFFF0388F), them: const Color(0xFF338CED))
    : (me: const Color(0xFFD81F7D), them: const Color(0xFF257DE0));

class QuizCompareScreen extends StatefulWidget {
  final String pid;
  final String? name;
  const QuizCompareScreen({super.key, required this.pid, this.name});

  @override
  State<QuizCompareScreen> createState() => _QuizCompareScreenState();
}

class _QuizCompareScreenState extends State<QuizCompareScreen> {
  final svc = QuizService.instance;
  String _period = 'week';
  String _tab = 'overview';
  QuizCmpMetric _metric = QuizCmpMetric.points;
  Map<String, dynamic>? _data;
  bool _loading = true;
  Object? _failed;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final mine = ++_seq;
    setState(() {
      _loading = true;
      _failed = null;
    });
    // Réciprocité: nos statistiques retirées, le serveur ne nous rend rien —
    // le dire sans appeler, sinon le vide se lirait « il ne partage pas ».
    if (_selfHidden) {
      setState(() => _loading = false);
      return;
    }
    Map<String, dynamic>? v;
    Object? failed;
    try {
      v = await svc.compare(widget.pid,
          since: _period == 'week' ? quizAddDays(quizDayOf(), -6) : null);
    } catch (e) {
      failed = e;
    }
    if (!mounted || mine != _seq) return;
    setState(() {
      _data = v;
      _failed = failed;
      _loading = false;
    });
  }

  bool get _selfHidden =>
      UserSettings.instance.hasAuthToken && svc.quizPublic == false;

  String get _them {
    final n = widget.name?.trim();
    return n == null || n.isEmpty ? context.l10n.quizAnonPlayer : n;
  }

  String _num(num? v) => v == null
      ? '–'
      : NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
          .format(v);

  String _secs(num? v) => v == null
      ? '–'
      : '${NumberFormat('0.0', Localizations.localeOf(context).toString()).format(v)} ${context.l10n.quizCmpSeconds}';

  String _seriesName(String s) {
    final l = context.l10n;
    return switch (s) {
      'games' => l.quizSeriesGames,
      'scene' => l.quizSeriesScene,
      'micro8' => l.quizSeriesMicro8,
      'micro16' => l.quizSeriesMicro16,
      _ => s,
    };
  }

  String _kindName(String k) {
    final l = context.l10n;
    return switch (k) {
      'album' => l.quizKindNameAlbum,
      'artist' => l.quizKindNameArtist,
      'title' => l.quizKindNameTitle,
      'production' => l.quizKindNameProduction,
      _ => k,
    };
  }

  String _dayLabel(String d) => DateFormat.MMMEd(
          Localizations.localeOf(context).toString())
      .format(DateTime.parse('${d}T12:00:00'));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final c = _seriesColors(theme.brightness);
    return Scaffold(
      appBar: AppBar(title: Text(l.quizCmpTitle)),
      body: ListView(
        // La coquille réserve la place du mini lecteur dans la marge basse
        // du MediaQuery; un padding posé à la main la remplace.
        padding: shellInset(context, const EdgeInsets.fromLTRB(16, 4, 16, 32)),
        children: [
          // Nous contre lui.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              Expanded(child: _keyed(c.me, l.quizCmpYou, theme.textTheme.titleSmall)),
              Text(l.quizCmpVs.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline)),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _keyed(c.them, _them, theme.textTheme.titleSmall),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 'week', label: Text(l.quizTabWeek)),
              ButtonSegment(value: 'all', label: Text(l.quizTabAll)),
            ],
            selected: {_period},
            onSelectionChanged: (v) {
              _period = v.first;
              _load();
            },
          ),
          const SizedBox(height: 8),
          _chips(
            {
              'overview': l.quizCmpTabOverview,
              'series': l.quizCmpTabSeries,
              'kinds': l.quizCmpTabKinds,
              'platforms': l.quizCmpTabPlatforms,
            },
            _tab,
            (k) => setState(() => _tab = k),
          ),
          const SizedBox(height: 12),
          ..._body(l, theme, c),
        ],
      ),
    );
  }

  /// Un nom précédé du trait de sa couleur: l'identité ne tient pas à la
  /// couleur seule.
  Widget _keyed(Color color, String text, TextStyle? style) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 14, height: 3, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: style, overflow: TextOverflow.ellipsis)),
        ],
      );

  Widget _chips(Map<String, String> items, String selected, ValueChanged<String> onTap) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final e in items.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: ChoiceChip(
                label: Text(e.value),
                selected: e.key == selected,
                showCheckmark: false,
                onSelected: (_) => onTap(e.key),
              ),
            ),
        ]),
      );

  List<Widget> _body(AppLocalizations l, ThemeData theme, ({Color me, Color them}) c) {
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline);
    if (svc.compareMissing) return [Text(l.quizBoardSoon, style: muted)];
    if (_selfHidden) return [Text(l.quizCmpNeedPublic, style: muted)];
    if (_loading) {
      return [const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))];
    }
    if (_failed != null) return [LoadErrorView(error: _failed!, onRetry: _load)];
    final d = _data;
    if (d == null) {
      // Sans compte, le serveur ne rend rien non plus (réciprocité).
      final why = _period != 'all'
          ? l.quizCmpEmpty
          : UserSettings.instance.hasAuthToken
              ? l.quizCmpHidden
              : l.quizCmpOnlyThem;
      return [Text(why, style: muted)];
    }
    final totals = d['totals'] is Map ? d['totals'] as Map : const {};
    final me = totals['me'] is Map ? totals['me'] as Map : null;
    final them = totals['them'] is Map ? totals['them'] as Map : null;
    List<Map> list(String k) => [for (final x in (d[k] as List? ?? const [])) if (x is Map) x];

    if (_tab != 'overview') {
      final rows = _tab == 'series'
          ? (list('by_series')..sort((a, b) => kQuizSeriesOrder.indexOf('${a['key']}').compareTo(kQuizSeriesOrder.indexOf('${b['key']}'))))
          : list(_tab == 'kinds' ? 'by_kind' : 'by_platform');
      if (rows.isEmpty) return [Text(l.quizCmpEmpty, style: muted)];
      String name(String k) => _tab == 'series' ? _seriesName(k) : _tab == 'kinds' ? _kindName(k) : k;
      return [for (final r in rows) _cell(theme, c, name('${r['key']}'), r['me'] as Map?, r['them'] as Map?)];
    }

    final days = list('by_day');
    final duel = d['duel'] is Map ? d['duel'] as Map : null;
    return [
      if (days.isNotEmpty) ...[
        _chips(
          {
            for (final m in QuizCmpMetric.values)
              m.name: switch (m) {
                QuizCmpMetric.points => l.quizCmpMetricPoints,
                QuizCmpMetric.accuracy => l.quizCmpMetricAccuracy,
                QuizCmpMetric.cumul => l.quizCmpMetricCumul,
              },
          },
          _metric.name,
          (k) => setState(() => _metric = QuizCmpMetric.values.byName(k)),
        ),
        const SizedBox(height: 8),
        _QuizCmpChart(
          series: quizCmpSeries(days, _metric),
          colors: c,
          percent: _metric == QuizCmpMetric.accuracy,
          meName: l.quizCmpYou,
          themName: _them,
          noneLabel: l.quizCmpNone,
          format: (v) => _metric == QuizCmpMetric.accuracy ? '${v.round()} %' : _num(v.round()),
          dayLabel: _dayLabel,
          shortDay: (d) => DateFormat.MMMd(Localizations.localeOf(context).toString()).format(DateTime.parse('${d}T12:00:00')),
        ),
        const SizedBox(height: 8),
      ],
      _row(theme, l.quizCmpPoints, me?['points'] as num?, them?['points'] as num?, _num),
      _row(theme, l.quizCmpAccuracy, quizCmpPct(me), quizCmpPct(them), (v) => v == null ? '–' : '$v %'),
      _row(theme, l.quizCmpGames, me?['games'] as num?, them?['games'] as num?, _num),
      _row(theme, l.quizCmpSpeed, me?['seconds'] as num?, them?['seconds'] as num?, _secs, lowerIsBetter: true),
      _row(theme, l.quizCmpBest, me?['best'] as num?, them?['best'] as num?, _num, last: true),
      if (duel != null && ((duel['games'] as num?) ?? 0) > 0) ...[
        const SizedBox(height: 16),
        Text(l.quizCmpDuel.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.outline, letterSpacing: .8)),
        _row(theme, l.quizCmpDuelWins, duel['me'] as num?, duel['them'] as num?, _num, last: true),
        Text(l.quizCmpDuelFoot(((duel['games'] as num?) ?? 0).toInt(), ((duel['ties'] as num?) ?? 0).toInt()),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
      ],
      if (me == null) ...[const SizedBox(height: 8), Text(l.quizCmpOnlyThem, style: muted)],
      // La même chose que la courbe, en liste: tout ce que dit la bulle de
      // survol est aussi lisible sans elle.
      if (days.isNotEmpty)
        Theme(
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(l.quizCmpTabDays, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
            children: [
              for (final r in days) _cell(theme, c, _dayLabel('${r['key']}'), r['me'] as Map?, r['them'] as Map?),
            ],
          ),
        ),
    ];
  }

  /// « valeur · libellé · valeur », la meilleure en gras.
  Widget _row(ThemeData theme, String label, num? a, num? b, String Function(num?) fmt,
      {bool lowerIsBetter = false, bool last = false}) {
    final w = quizCmpWinner(a, b, lowerIsBetter: lowerIsBetter);
    TextStyle? side(bool win) => theme.textTheme.titleMedium?.copyWith(
          fontWeight: win ? FontWeight.w800 : FontWeight.w500,
          color: win ? theme.colorScheme.onSurface : theme.colorScheme.outline,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: last
          ? null
          : BoxDecoration(border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: .5)))),
      child: Row(children: [
        Expanded(child: Text(fmt(a), style: side(w == 1))),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
        Expanded(child: Text(fmt(b), style: side(w == -1), textAlign: TextAlign.end)),
      ]),
    );
  }

  /// Une case d'un découpage: deux barres de réussite face à face, les points dessous.
  Widget _cell(ThemeData theme, ({Color me, Color them}) c, String label, Map? me, Map? them) {
    final a = quizCmpPct(me), b = quizCmpPct(them), w = quizCmpWinner(a, b);
    final small = theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.outline, fontFeatures: const [FontFeature.tabularFigures()]);
    Widget side(Map? s, int? p, Color color, bool win, bool mine) {
      if (s == null) {
        return Align(
          alignment: mine ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
          child: Text(context.l10n.quizCmpNone, style: small),
        );
      }
      return Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Stack(children: [
                Container(color: theme.colorScheme.surfaceContainerHighest),
                // Nos barres poussent vers le centre, celles de l'autre aussi.
                Align(
                  alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: ((p ?? 0) / 100).clamp(0.0, 1.0),
                    child: Container(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 3),
          Text('${p ?? 0} % · ${_num(s['points'] as num?)} ${context.l10n.quizPts}',
              style: win ? small?.copyWith(color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600) : small),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Row(children: [
          Expanded(child: side(me, a, c.me, w == 1, true)),
          const SizedBox(width: 12),
          Expanded(child: side(them, b, c.them, w == -1, false)),
        ]),
      ]),
    );
  }
}

/// La courbe: deux lignes sur un axe, temps à l'échelle des DATES (une période
/// sans jeu se voit comme un plat). Survol, doigt ou flèches: un repère
/// vertical sur le jour le plus proche et une bulle avec les deux valeurs.
class _QuizCmpChart extends StatefulWidget {
  final ({List<String> days, List<num?> me, List<num?> them}) series;
  final ({Color me, Color them}) colors;
  final bool percent;
  final String meName, themName, noneLabel;
  final String Function(num) format;
  final String Function(String) dayLabel, shortDay;
  const _QuizCmpChart({
    required this.series,
    required this.colors,
    required this.percent,
    required this.meName,
    required this.themName,
    required this.noneLabel,
    required this.format,
    required this.dayLabel,
    required this.shortDay,
  });

  @override
  State<_QuizCmpChart> createState() => _QuizCmpChartState();
}

class _QuizCmpChartState extends State<_QuizCmpChart> {
  int? _at;
  final _focus = FocusNode();

  @override
  void didUpdateWidget(covariant _QuizCmpChart old) {
    super.didUpdateWidget(old);
    if (_at != null && _at! >= widget.series.days.length) _at = null;
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  static const _ml = 44.0, _mr = 12.0, _mt = 12.0, _mb = 22.0;

  double _x(int i, double w) {
    final s = widget.series, n = s.days.length;
    final t0 = DateTime.parse('${s.days.first}T12:00:00').millisecondsSinceEpoch;
    final t1 = DateTime.parse('${s.days.last}T12:00:00').millisecondsSinceEpoch;
    if (n == 1 || t1 == t0) return _ml + (w - _ml - _mr) / 2;
    final ti = DateTime.parse('${s.days[i]}T12:00:00').millisecondsSinceEpoch;
    return _ml + (ti - t0) / (t1 - t0) * (w - _ml - _mr);
  }

  int _nearest(double px, double w) {
    var best = 0;
    var d = double.infinity;
    for (var i = 0; i < widget.series.days.length; i++) {
      final k = (_x(i, w) - px).abs();
      if (k < d) {
        d = k;
        best = i;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = widget.series, n = s.days.length;
    final vals = [...s.me, ...s.them].whereType<num>();
    final top = widget.percent ? 100.0 : quizCmpNiceMax(vals.isEmpty ? 1 : vals.reduce(math.max));
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = 210.0;
      void pick(Offset p) => setState(() => _at = _nearest(p.dx, w));
      final at = _at;
      return Focus(
        focusNode: _focus,
        onKeyEvent: (_, e) {
          if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
          final step = e.logicalKey == LogicalKeyboardKey.arrowRight
              ? 1
              : e.logicalKey == LogicalKeyboardKey.arrowLeft
                  ? -1
                  : 0;
          if (step == 0) return KeyEventResult.ignored;
          setState(() => _at = ((_at ?? n - 1) + (_at == null ? 0 : step)).clamp(0, n - 1));
          return KeyEventResult.handled;
        },
        child: MouseRegion(
          onHover: (e) => pick(e.localPosition),
          onExit: (_) => setState(() => _at = null),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (e) {
              _focus.requestFocus();
              pick(e.localPosition);
            },
            onHorizontalDragUpdate: (e) => pick(e.localPosition),
            child: SizedBox(
              width: w,
              height: h,
              child: Stack(children: [
                CustomPaint(
                  size: Size(w, h),
                  painter: _ChartPainter(
                    series: s,
                    top: top,
                    x: (i) => _x(i, w),
                    colors: widget.colors,
                    grid: theme.colorScheme.outlineVariant.withValues(alpha: .6),
                    axis: theme.textTheme.labelSmall!.copyWith(color: theme.colorScheme.outline),
                    surface: theme.colorScheme.surface,
                    cross: at == null ? null : _x(at, w),
                    crossColor: theme.colorScheme.outline,
                    format: widget.format,
                    shortDay: widget.shortDay,
                    ml: _ml, mr: _mr, mt: _mt, mb: _mb,
                  ),
                ),
                if (at != null) _tip(theme, at, _x(at, w), w),
              ]),
            ),
          ),
        ),
      );
    });
  }

  Widget _tip(ThemeData theme, int at, double px, double w) {
    final s = widget.series;
    Widget line(Color color, num? v, String name) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 14, height: 2, color: color),
          const SizedBox(width: 7),
          Text(v == null ? widget.noneLabel : widget.format(v),
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
          const SizedBox(width: 6),
          Text(name, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
        ]);
    final right = px / w > .6;
    return Positioned(
      top: 4,
      left: right ? null : px + 10,
      right: right ? w - px + 10 : null,
      child: IgnorePointer(
        child: Material(
          elevation: 4,
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(widget.dayLabel(s.days[at]), style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline)),
              const SizedBox(height: 3),
              line(widget.colors.me, s.me[at], widget.meName),
              line(widget.colors.them, s.them[at], widget.themName),
            ]),
          ),
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final ({List<String> days, List<num?> me, List<num?> them}) series;
  final double top, ml, mr, mt, mb;
  final double Function(int) x;
  final ({Color me, Color them}) colors;
  final Color grid, surface, crossColor;
  final TextStyle axis;
  final double? cross;
  final String Function(num) format;
  final String Function(String) shortDay;

  _ChartPainter({
    required this.series,
    required this.top,
    required this.x,
    required this.colors,
    required this.grid,
    required this.axis,
    required this.surface,
    required this.cross,
    required this.crossColor,
    required this.format,
    required this.shortDay,
    required this.ml,
    required this.mr,
    required this.mt,
    required this.mb,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, n = series.days.length;
    double y(num v) => mt + (1 - v / top) * (h - mt - mb);
    void text(String s, Offset at, {TextAlign align = TextAlign.left}) {
      final tp = TextPainter(text: TextSpan(text: s, style: axis), textDirection: ui.TextDirection.ltr)..layout();
      final dx = switch (align) {
        TextAlign.right => at.dx - tp.width,
        TextAlign.center => at.dx - tp.width / 2,
        _ => at.dx,
      };
      tp.paint(canvas, Offset(dx, at.dy - tp.height / 2));
    }

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in const [0.0, .25, .5, .75, 1.0]) {
      final v = f * top, yy = y(v);
      canvas.drawLine(Offset(ml, yy), Offset(w - mr, yy), gridPaint);
      text(format(v), Offset(ml - 6, yy), align: TextAlign.right);
    }
    // Trois repères de date: les extrémités et le jour le plus proche du
    // MILIEU du temps.
    var mid = 0;
    final centre = (ml + w - mr) / 2;
    for (var i = 1; i < n; i++) {
      if ((x(i) - centre).abs() < (x(mid) - centre).abs()) mid = i;
    }
    for (final i in {0, mid, n - 1}) {
      final align = n > 1 && i == 0
          ? TextAlign.left
          : n > 1 && i == n - 1
              ? TextAlign.right
              : TextAlign.center;
      text(shortDay(series.days[i]), Offset(x(i), h - mb / 2 + 2), align: align);
    }
    if (cross != null) {
      canvas.drawLine(Offset(cross!, mt), Offset(cross!, h - mb), Paint()..color = crossColor..strokeWidth = 1);
    }
    void draw(List<num?> vals, Color color) {
      final path = Path();
      var pen = false;
      for (var i = 0; i < n; i++) {
        final v = vals[i];
        if (v == null) {
          pen = false;
          continue;
        }
        if (pen) {
          path.lineTo(x(i), y(v));
        } else {
          path.moveTo(x(i), y(v));
        }
        pen = true;
      }
      canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round);
      // Des points tant qu'ils restent lisibles; toujours sur un jour isolé et
      // sur le dernier. Anneau de la couleur du fond: lisibles au croisement.
      for (var i = 0; i < n; i++) {
        final v = vals[i];
        if (v == null) continue;
        final alone = (i == 0 || vals[i - 1] == null) && (i == n - 1 || vals[i + 1] == null);
        final last = vals.skip(i + 1).every((u) => u == null);
        if (n > 31 && !alone && !last) continue;
        final c = Offset(x(i), y(v)), r = last ? 4.0 : 3.0;
        canvas.drawCircle(c, r + 2, Paint()..color = surface);
        canvas.drawCircle(c, r, Paint()..color = color);
      }
    }

    draw(series.them, colors.them);
    draw(series.me, colors.me);
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) =>
      old.series != series || old.top != top || old.cross != cross || old.colors != colors || old.grid != grid;
}
