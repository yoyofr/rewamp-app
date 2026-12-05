// Blind test (onglet) — portage de webapp/quiz.js: un extrait, quatre réponses.
// Quatre séries (jeux, demoscene, micros 8 et 16 bits), chacune avec sa SÉRIE
// DU JOUR (même tirage pour tous, jugée par le serveur, jours précédents
// rejouables) et une partie libre d'entraînement. Tirage et score:
// quiz_core.dart (même code que le web, testé contre lui); réseau et scores:
// quiz_service.dart; extraits joués SANS rien révéler: quiz_playback.dart.
//
// Une colonne de sections, dans l'ordre d'usage — la mise en page du web sur
// téléphone: le JOUR choisi et ses quatre séries, le classement, mon bilan,
// l'entraînement, puis les quiz SUR MESURE (quiz_custom_screen.dart: critères,
// quiz enregistrés, lien partagé — ouvert sur le web, même tirage).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import 'account_screen.dart';
import 'artwork_image.dart';
import 'l10n.dart';
import 'player_controller.dart';
import 'quiz_compare_screen.dart';
import 'quiz_core.dart';
import 'quiz_custom_screen.dart';
import 'quiz_playback.dart';
import 'quiz_service.dart';
import 'rewamp_db.dart';
import 'shell_insets.dart';
import 'user_settings.dart';

const _seriesIcon = {
  'games': Icons.sports_esports_outlined,
  'scene': Icons.graphic_eq,
  'micro8': Icons.computer_outlined,
  'micro16': Icons.save_outlined,
};

String _seriesName(AppLocalizations l, String s) => switch (s) {
      'games' => l.quizSeriesGames,
      'scene' => l.quizSeriesScene,
      'micro8' => l.quizSeriesMicro8,
      _ => l.quizSeriesMicro16,
    };

String _seriesHint(AppLocalizations l, String s) => switch (s) {
      'games' => l.quizSeriesHintGames,
      'scene' => l.quizSeriesHintScene,
      'micro8' => l.quizSeriesHintMicro8,
      _ => l.quizSeriesHintMicro16,
    };

/// Une graine de quiz sur mesure (le lien la porte: même graine = même tirage).
String quizNewSeed() {
  final r = math.Random();
  const a = '0123456789abcdefghijklmnopqrstuvwxyz';
  return String.fromCharCodes([for (var i = 0; i < 6; i++) a.codeUnitAt(r.nextInt(a.length))]);
}

/// La clé d'un quiz sur mesure: `custom/<graine>?<critères>` — la même que le web.
String quizCustomKey(String seed, QuizCriteria c) {
  final p = c.toParams();
  return p.isEmpty ? 'custom/$seed' : 'custom/$seed?$p';
}

/// Le lien web d'un quiz sur mesure (l'app n'ouvre pas encore ces liens).
String quizShareUrl(String h) => 'https://rewamp.app/web/#/quiz/$h';

/// Une clé `custom/<graine>?…` relue: null si elle ne tient pas.
({String seed, QuizCriteria c})? quizParseKey(String h) {
  final m = RegExp(r'^custom/([a-z0-9]{3,12})(?:\?(.*))?$').firstMatch(h);
  if (m == null) return null;
  Map<String, String> p;
  try {
    p = Uri.splitQueryString(m.group(2) ?? '');
  } catch (_) {
    p = const {};
  }
  return (seed: m.group(1)!, c: QuizCriteria.fromParams(p));
}

/// Résumé lisible des critères (titre de la partie, nom proposé à l'enregistrement).
String quizCriteriaLabel(AppLocalizations l, QuizCriteria c) {
  String some(List<String> v) => v.isEmpty ? '' : (v.length > 2 ? '${v.take(2).join(', ')}…' : v.join(', '));
  final parts = [
    c.series.map((s) => _seriesName(l, s)).join(' + '),
    some(c.cols),
    some(c.platforms),
    some([for (final a in c.artists) a.name]),
    some([for (final a in c.albums) a.name]),
    for (final d in kQuizListDims) some(c.lists[d.$2] ?? const []),
    if (c.y0 != null || c.y1 != null) '${c.y0 ?? '…'}–${c.y1 ?? '…'}',
    if (c.podium) l.quizPodiumOnly,
  ].where((x) => x.isNotEmpty).join(' · ');
  return parts.isEmpty ? l.quizWholeCatalogue : parts;
}

void quizShareLink(AppLocalizations l, String h, String name) =>
    unawaited(SharePlus.instance.share(ShareParams(text: 'Rewamp · ${l.quizTitle} — $name\n${quizShareUrl(h)}')));

String _askText(AppLocalizations l, String kind) => switch (kind) {
      'album' => l.quizAskAlbum,
      'artist' => l.quizAskArtist,
      'production' => l.quizAskProduction,
      _ => l.quizAskTitle,
    };

Color _tone(int pct) => pct >= 70
    ? const Color(0xFF34C759)
    : pct >= 40
        ? const Color(0xFFFFB020)
        : const Color(0xFFE5484D);

int _pctOf(Map<String, dynamic> r) {
  final n = (r['n'] as num?)?.toInt() ?? 0, c = (r['c'] as num?)?.toInt() ?? 0;
  return n > 0 ? (c * 100 / n).round() : 0;
}

/// Pastille de calendrier: la couleur du score d'une série jouée, ou un rond
/// CREUX pour une série à faire.
class _CalDot extends StatelessWidget {
  final Color? color;
  final Color hollow;
  const _CalDot(this.color, {required this.hollow});

  @override
  Widget build(BuildContext context) => Container(
        width: 6,
        height: 6,
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: color == null ? Border.all(color: hollow, width: 1.5) : null,
        ),
      );
}

/// Une pastille par question (verte juste, rouge fausse).
class _Pips extends StatelessWidget {
  final String g;
  final double size;
  const _Pips(this.g, {this.size = 9});
  @override
  Widget build(BuildContext context) => Wrap(spacing: size * .45, runSpacing: size * .45, children: [
        for (final m in g.split(''))
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: m == '1' ? const Color(0xFF34C759) : const Color(0xFFE5484D),
            ),
          ),
      ]);
}

// ── Accueil du jeu ───────────────────────────────────────────────────────────
class QuizScreen extends StatefulWidget {
  final PlayerController controller;
  const QuizScreen({super.key, required this.controller});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final svc = QuizService.instance;
  String _day = quizDayOf();
  String _boardTab = 'day';

  @override
  void initState() {
    super.initState();
    svc.addListener(_changed);
    unawaited(svc.load().then((_) => svc.sync()));
    _loadBoards();
  }

  @override
  void dispose() {
    svc.removeListener(_changed);
    super.dispose();
  }

  late int _accountSerial = svc.accountSerial;

  void _changed() {
    if (!mounted) return;
    setState(() {});
    // Compte changé (connexion par e-mail): le classement affiché était celui
    // de l'ancien — le service l'a jeté, on le redemande.
    if (svc.accountSerial != _accountSerial) {
      _accountSerial = svc.accountSerial;
      _loadBoards();
    }
  }

  void _loadBoards() {
    unawaited(svc.loadQuizPublic());
    unawaited(svc.board('day', _day));
    if (_boardTab != 'day') unawaited(svc.board(_boardTab, _day));
  }

  bool _calOpen = false;
  String? _calMonth;

  void _setDay(String d) {
    final today = quizDayOf();
    setState(() => _day = quizDayNumber(d) < 1 ? quizAddDays(kQuizEpoch, 0) : (d.compareTo(today) > 0 ? today : d));
    _loadBoards();
  }

  Future<void> _open(String series, String? day) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => QuizGameScreen(controller: widget.controller, series: series, day: day),
    ));
    if (mounted) _loadBoards();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.quizTitle)),
      body: RefreshIndicator(
        onRefresh: () async {
          await svc.sync(force: true);
          _loadBoards();
        },
        child: ListView(
          // shellInset: le mini lecteur et la barre de navigation FLOTTENT par-
          // dessus; un padding posé à la main remplace la marge qu'ils rendent.
          padding: shellInset(context, const EdgeInsets.fromLTRB(16, 4, 16, 32)),
          children: [
            Text(l.quizIntroShort(kQuizRounds, kQuizListenS), style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            _panel(_dayPanel(l)),
            _panel(_boardPanel(l)),
            _panel(_statsPanel(l)),
            _panel(_trainingPanel(l)),
            _panel(_makePanel(l)),
          ],
        ),
      ),
    );
  }

  Widget _panel(Widget child) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(padding: const EdgeInsets.all(12), child: child),
      );

  Widget _title(IconData icon, String text, {Widget? trailing}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
          if (trailing != null) trailing,
        ]),
      );

  /// Jour de semaine, jour et mois abrégés, dans la langue de l'interface.
  String _dayLabel(BuildContext context, String day) {
    final loc = Localizations.localeOf(context).toLanguageTag();
    final d = DateTime.parse('${day}T12:00:00');
    try {
      return DateFormat.MMMEd(loc).format(d);
    } catch (_) {
      return day;
    }
  }

  Widget _dayPanel(AppLocalizations l) {
    final today = quizDayOf();
    final by = (svc.boardCached('day', _day)?['by_series'] as Map?) ?? const {};
    final rs = [for (final s in kQuizSeriesOrder) svc.resultOf(s, _day)];
    final done = rs.whereType<Map<String, dynamic>>().toList();
    final pts = done.fold<int>(0, (a, r) => a + ((r['p'] as num?)?.toInt() ?? 0));
    final sum = done.isEmpty
        ? l.quizDayDone(0, kQuizSeriesOrder.length)
        : '${l.quizDayDone(done.length, kQuizSeriesOrder.length)} · $pts ${l.quizPts}';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        IconButton(
          tooltip: l.quizPrevDay,
          onPressed: quizDayNumber(_day) > 1 ? () => _setDay(quizAddDays(_day, -1)) : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            // Le libellé ouvre le CALENDRIER du mois (comme le web): chaque
            // jour y montre ce qu'on a joué, ce qu'un sélecteur système ne
            // sait pas dire.
            onTap: () => setState(() {
              _calOpen = !_calOpen;
              _calMonth = quizMonthOf(_day);
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(children: [
                Text(_day == today ? l.quizToday : _dayLabel(context, _day),
                    style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(l.quizNum(quizDayNumber(_day)), style: Theme.of(context).textTheme.bodySmall),
                  Icon(_calOpen ? Icons.expand_less : Icons.expand_more, size: 16),
                ]),
              ]),
            ),
          ),
        ),
        IconButton(
          tooltip: l.quizNextDay,
          onPressed: _day.compareTo(today) < 0 ? () => _setDay(quizAddDays(_day, 1)) : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ]),
      if (_day != today)
        Align(
            child: TextButton(
                onPressed: () {
                  _calOpen = false;
                  _setDay(today);
                },
                child: Text(l.quizBackToday))),
      if (_calOpen) _calendar(l),
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(sum, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      ),
      for (var k = 0; k < kQuizSeriesOrder.length; k++) _seriesRow(l, kQuizSeriesOrder[k], rs[k], by[kQuizSeriesOrder[k]]),
    ]);
  }

  /// Calendrier d'un mois (webapp/quiz.js calendarHtml): chaque jour passé
  /// porte UNE pastille par série — jouée: la couleur de son score, à faire:
  /// creuse. Ni jour futur, ni jour d'avant le n° 1. Choisir un jour referme.
  Widget _calendar(AppLocalizations l) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final today = quizDayOf(), first = quizMonthOf(kQuizEpoch), last = quizMonthOf(today);
    var month = _calMonth ?? quizMonthOf(_day);
    if (month.compareTo(first) < 0 || month.compareTo(last) > 0) month = quizMonthOf(_day);
    final loc = Localizations.localeOf(context).toLanguageTag();
    String label;
    try {
      // Forme AUTONOME du mois (LLLL), pas le génitif de MMMM.
      label = DateFormat('LLLL y', loc).format(DateTime.parse('$month-15T12:00:00'));
      label = label.isEmpty ? month : label[0].toUpperCase() + label.substring(1);
    } catch (_) {
      label = month;
    }
    final wd = [
      for (var i = 0; i < 7; i++)
        () {
          try {
            return DateFormat.EEEEE(loc).format(DateTime.utc(2024, 1, 1 + i)); // 2024-01-01 = lundi
          } catch (_) {
            return '';
          }
        }()
    ];
    var todo = 0;
    final cells = <Widget>[];
    for (final d in quizMonthCells(month)) {
      if (d == null) {
        cells.add(const SizedBox.shrink());
        continue;
      }
      final dayNum = Text('${int.parse(d.substring(8))}', style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]));
      if (!(quizDayNumber(d) >= 1 && d.compareTo(today) <= 0)) {
        cells.add(Center(child: Opacity(opacity: .35, child: dayNum)));
        continue;
      }
      final sel = d == _day;
      final dots = <Widget>[];
      for (final s in kQuizSeriesOrder) {
        final r = svc.resultOf(s, d);
        if (r == null) todo++;
        dots.add(_CalDot(r == null ? null : _tone(_pctOf(r)), hollow: sel ? cs.onPrimary : cs.onSurfaceVariant));
      }
      cells.add(Semantics(
        button: true,
        selected: sel,
        label: _dayLabel(context, d),
        child: Material(
          color: sel ? cs.primary : cs.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: d == today && !sel ? BorderSide(color: cs.primary, width: 2) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              _calOpen = false;
              _setDay(d);
            },
            child: DefaultTextStyle.merge(
              style: TextStyle(color: sel ? cs.onPrimary : cs.onSurface, fontSize: 14),
              child: ExcludeSemantics(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  dayNum,
                  const SizedBox(height: 4),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: dots),
                ]),
              ),
            ),
          ),
        ),
      ));
    }
    Widget grid(List<Widget> children, {double ratio = 1.1}) => GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: ratio,
          padding: EdgeInsets.zero,
          children: children,
        );
    final small = theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              IconButton(
                tooltip: l.quizPrevMonth,
                onPressed: month.compareTo(first) > 0 ? () => setState(() => _calMonth = quizShiftMonth(month, -1)) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(child: Text(label, textAlign: TextAlign.center, style: theme.textTheme.titleSmall)),
              IconButton(
                tooltip: l.quizNextMonth,
                onPressed: month.compareTo(last) < 0 ? () => setState(() => _calMonth = quizShiftMonth(month, 1)) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ]),
            grid([for (final x in wd) Center(child: Text(x, style: small))], ratio: 2.4),
            const SizedBox(height: 4),
            grid(cells),
            const SizedBox(height: 6),
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, runSpacing: 4, children: [
              Text('${todo > 0 ? l.quizCalTodo(todo) : l.quizCalAllDone} ·', style: small),
              _CalDot(null, hollow: cs.onSurfaceVariant),
              Text(l.quizLegendTodo, style: small),
              const SizedBox(width: 4),
              _CalDot(_tone(100), hollow: cs.onSurfaceVariant),
              _CalDot(_tone(50), hollow: cs.onSurfaceVariant),
              _CalDot(_tone(0), hollow: cs.onSurfaceVariant),
              Text(l.quizLegendDone, style: small),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _seriesRow(AppLocalizations l, String s, Map<String, dynamic>? r, Object? b) {
    String crowd = '';
    if (b is Map && ((b['players'] as num?) ?? 0) > 0) {
      final players = (b['players'] as num).toInt(), rank = (b['rank'] as num?)?.toInt();
      // Anonyme: `rank` est un rang fantôme, hors des `players` — « 11e sur 10 » serait faux.
      crowd = r != null && rank != null && UserSettings.instance.accountHasEmail ? l.quizRankOf(rank, players) : l.quizCrowd(players, (b['avg_pct'] as num?)?.toInt() ?? 0);
    }
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Icon(_seriesIcon[s], color: theme.colorScheme.onSecondaryContainer),
      ),
      title: Text(_seriesName(l, s)),
      subtitle: r != null
          ? Padding(padding: const EdgeInsets.only(top: 4), child: _Pips('${r['g'] ?? ''}'))
          : Text(_seriesHint(l, s), maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: r != null
          ? Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('${_pctOf(r)} %', style: theme.textTheme.titleMedium?.copyWith(color: _tone(_pctOf(r)))),
              Text([('${r['p'] ?? 0} ${l.quizPts}'), if (crowd.isNotEmpty) crowd].join(' · '), style: theme.textTheme.bodySmall),
            ])
          : Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
              FilledButton.tonalIcon(
                onPressed: () => _open(s, _day),
                icon: const Icon(Icons.play_arrow, size: 18),
                label: Text(l.quizPlay),
              ),
              if (crowd.isNotEmpty) Text(crowd, style: theme.textTheme.bodySmall),
            ]),
      onTap: () => _open(s, _day),
    );
  }

  Widget _boardPanel(AppLocalizations l) {
    final theme = Theme.of(context);
    final tabs = SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: 'day', label: Text(_day == quizDayOf() ? l.quizTabToday : l.quizTabDay)),
        ButtonSegment(value: 'week', label: Text(l.quizTabWeek)),
        ButtonSegment(value: 'all', label: Text(l.quizTabAll)),
      ],
      selected: {_boardTab},
      onSelectionChanged: (v) {
        setState(() => _boardTab = v.first);
        _loadBoards();
      },
    );
    Widget body;
    final b = svc.boardCached(_boardTab, _day);
    if (svc.boardMissing) {
      body = Text(l.quizBoardSoon);
    } else if (!svc.boardKnown(_boardTab, _day)) {
      body = const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator()));
    } else if (b == null || (((b['players'] as num?) ?? 0) == 0 && b['me'] is! Map)) {
      body = Text(l.quizBoardEmpty);
    } else {
      final top = [for (final x in (b['top'] as List? ?? const [])) if (x is Map) x];
      final me = b['me'] is Map ? b['me'] as Map : null;
      final inTop = me != null && top.any((x) => x['me'] == true);
      final players = (b['players'] as num?)?.toInt() ?? 0, avg = (b['avg_pct'] as num?)?.toInt() ?? 0;
      // `shadow`: compte anonyme, rang qu'il OCCUPERAIT — il n'est pas des `players`.
      final ghost = me != null && me['shadow'] == true;
      final ghostRank = ghost ? (me['rank'] as num?)?.toInt() : null;
      final better = me != null && !ghost && players > 1 ? ((players - ((me['rank'] as num?)?.toInt() ?? players)) * 100 / (players - 1)).round() : null;
      Widget line(Map x) {
        final isMe = x['me'] == true, rank = (x['rank'] as num?)?.toInt() ?? 0;
        final total = (x['total'] as num?)?.toInt() ?? 0, correct = (x['correct'] as num?)?.toInt() ?? 0;
        final name = (x['name'] as String?)?.trim();
        // Un AUTRE joueur que le serveur désigne (`pid`) se touche: comparaison
        // de ses statistiques aux nôtres. Sans `pid` (retiré, nous, anonyme),
        // la ligne reste inerte.
        final pid = isMe ? null : x['pid'] as String?;
        final row = Container(
          decoration: !isMe
              ? null
              : x['shadow'] == true
                  ? BoxDecoration(border: Border.all(color: theme.colorScheme.primary.withValues(alpha: .5)))
                  : BoxDecoration(color: theme.colorScheme.primaryContainer.withValues(alpha: .4)),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          child: Row(children: [
            SizedBox(width: 32, child: Align(alignment: AlignmentDirectional.centerStart, child: _RankBadge(rank))),
            Expanded(
              child: Text(
                '${name == null || name.isEmpty ? l.quizAnonPlayer : name}${isMe ? ' ${l.quizYou}' : ''}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text('${total > 0 ? (correct * 100 / total).round() : 0} %', style: theme.textTheme.bodySmall),
            const SizedBox(width: 12),
            Text('${(x['points'] as num?)?.toInt() ?? 0}', style: theme.textTheme.titleSmall),
          ]),
        );
        if (pid == null || pid.isEmpty) return row;
        return Tooltip(
          message: l.quizCmpOpen,
          waitDuration: const Duration(milliseconds: 600),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => QuizCompareScreen(pid: pid, name: name),
            )),
            child: row,
          ),
        );
      }

      final pub = svc.quizPublic;
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Hauteur bornée, la liste défile; notre ligne, hors du haut du
        // classement, reste dessous quel que soit le défilement.
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: math.min(400, MediaQuery.sizeOf(context).height * .46)),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [for (final x in top) line(x)],
          ),
        ),
        if (me != null && !inTop) ...[const Center(child: Text('⋯')), line(me)],
        const SizedBox(height: 6),
        Text([l.quizBoardFoot(players, avg), if (better != null) l.quizBetterThan(better)].join(' · '),
            style: theme.textTheme.bodySmall),
        if (ghostRank != null)
          Text(l.quizShadowRank(ghostRank), style: theme.textTheme.bodySmall)
        else if (!UserSettings.instance.hasAuthToken)
          Text(l.quizSignInBoard, style: theme.textTheme.bodySmall),
        // « Mes statistiques sont visibles » vit dans l'écran Compte; coupé,
        // la comparaison l'est aussi dans l'autre sens: on le dit ici, avec
        // le chemin vers le réglage.
        if (pub == false) ...[
          const SizedBox(height: 8),
          Text(l.quizCmpNeedPublic, style: theme.textTheme.bodySmall),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () async {
                await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AccountScreen()));
                _loadBoards();
              },
              child: Text(l.quizCmpToSetting),
            ),
          ),
        ],
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _title(Icons.leaderboard_outlined, l.quizBoard),
      tabs,
      const SizedBox(height: 8),
      body,
    ]);
  }

  Widget _statsPanel(AppLocalizations l) {
    final st = quizStats(svc.results, quizDayOf());
    final theme = Theme.of(context);
    Widget tile(String v, String k) => SizedBox(
          width: 140,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(v, style: theme.textTheme.titleLarge),
            Text(k, style: theme.textTheme.bodySmall),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _title(Icons.show_chart, l.quizMyStats),
      if (st.games == 0)
        Text(l.quizNoStats)
      else ...[
        Wrap(spacing: 12, runSpacing: 12, children: [
          tile('${st.pct} %', l.quizStGood(st.right, st.asked)),
          tile('${st.points}', l.quizStPoints),
          tile('${st.done} / ${st.available}', l.quizStDone),
          tile('${st.streak}', l.quizStStreak(st.bestStreak)),
          tile('${st.perfect}', l.quizStPerfect),
        ]),
        const SizedBox(height: 12),
        for (final s in kQuizSeriesOrder)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              SizedBox(width: 120, child: Text(_seriesName(l, s), overflow: TextOverflow.ellipsis)),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    value: st.series[s]!.games > 0 ? st.series[s]!.pct / 100 : 0,
                    color: _tone(st.series[s]!.pct),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 110,
                child: Text(
                  st.series[s]!.games > 0 ? '${st.series[s]!.pct} % · ${l.quizNGames(st.series[s]!.games)}' : '—',
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.end,
                ),
              ),
            ]),
          ),
      ],
      if (!UserSettings.instance.hasAuthToken)
        Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.quizSignInHint, style: theme.textTheme.bodySmall)),
    ]);
  }

  Widget _trainingPanel(AppLocalizations l) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _title(Icons.casino_outlined, l.quizTraining),
        Text(l.quizTrainingHint, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in kQuizSeriesOrder) ActionChip(label: Text(_seriesName(l, s)), onPressed: () => _open(s, null)),
        ]),
      ]);
}

extension on _QuizScreenState {
  Widget _makePanel(AppLocalizations l) {
    final list = svc.savedList;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _title(Icons.tune, l.quizMakeTitle,
          trailing: FilledButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => QuizCustomScreen(controller: widget.controller),
            )),
            icon: const Icon(Icons.add, size: 18),
            label: Text(l.quizCreate),
          )),
      Text(l.quizCustomHint, style: Theme.of(context).textTheme.bodySmall),
      if (list.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(l.quizMyQuizzes, style: Theme.of(context).textTheme.titleSmall),
        for (final x in list)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text('${x['name'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () {
              final k = quizParseKey('${x['h']}');
              if (k == null) return;
              Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => QuizGameScreen(controller: widget.controller, series: 'custom', custom: k.c, seed: k.seed),
              ));
            },
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: l.quizShareLink,
                icon: const Icon(Icons.share, size: 18),
                onPressed: () => quizShareLink(l, '${x['h']}', '${x['name'] ?? ''}'),
              ),
              IconButton(
                tooltip: l.quizRemove,
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => svc.putSaved('${x['h']}', '${x['name'] ?? ''}', delete: true),
              ),
            ]),
          ),
      ],
    ]);
  }
}

/// Enregistrer un quiz sur mesure (nom + Enregistrer), ou le partager.
class _QuizSaveBox extends StatefulWidget {
  final String h, defaultName;
  const _QuizSaveBox({required this.h, required this.defaultName});
  @override
  State<_QuizSaveBox> createState() => _QuizSaveBoxState();
}

class _QuizSaveBoxState extends State<_QuizSaveBox> {
  late final _name = TextEditingController(text: widget.defaultName.length > 60 ? widget.defaultName.substring(0, 60) : widget.defaultName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, svc = QuizService.instance;
    return ListenableBuilder(
      listenable: svc,
      builder: (context, _) {
        final have = svc.savedOf(widget.h);
        final share = TextButton.icon(
          onPressed: () => quizShareLink(l, widget.h, '${have?['name'] ?? (_name.text.trim().isEmpty ? l.quizCustom : _name.text.trim())}'),
          icon: const Icon(Icons.share, size: 18),
          label: Text(l.quizShareLink),
        );
        if (have != null) {
          return Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
            Text(l.quizSavedAs('${have['name'] ?? ''}'), style: Theme.of(context).textTheme.bodySmall),
            share,
          ]);
        }
        return Column(children: [
          TextField(
            controller: _name,
            maxLength: 60,
            decoration: InputDecoration(labelText: l.quizQuizName, isDense: true, counterText: ''),
          ),
          Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
            TextButton(
              onPressed: () async {
                final n = _name.text.trim();
                await svc.putSaved(widget.h, n.isEmpty ? l.quizCustom : n);
                if (context.mounted) {
                  ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.quizSavedToast), duration: const Duration(seconds: 2)));
                }
              },
              child: Text(l.quizSave),
            ),
            share,
          ]),
        ]);
      },
    );
  }
}

// ── Une partie ───────────────────────────────────────────────────────────────
/// Le rang dans une pastille ronde; les trois premiers aux couleurs des
/// médailles (or, argent, bronze), comme le classement du web (.qz-rk).
class _RankBadge extends StatelessWidget {
  final int rank;
  const _RankBadge(this.rank);

  static const _medals = {
    1: (bg: Color(0xFFF2C230), fg: Color(0xFF3A2C00)),
    2: (bg: Color(0xFFC3C9D1), fg: Color(0xFF2A2F36)),
    3: (bg: Color(0xFFD99A5B), fg: Color(0xFF3A2000)),
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = _medals[rank];
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: m?.bg ?? cs.surfaceContainerHighest),
      child: Text(
        '$rank',
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          fontSize: rank >= 100 ? 10 : 12,
          fontWeight: FontWeight.w700,
          color: m?.fg ?? cs.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class QuizGameScreen extends StatefulWidget {
  final PlayerController controller;
  final String series;

  /// Le jour de la série du jour; null = partie libre (entraînement).
  final String? day;

  /// Quiz SUR MESURE: ses critères et sa graine (le tirage en dépend).
  final QuizCriteria? custom;
  final String? seed;
  const QuizGameScreen({super.key, required this.controller, required this.series, this.day, this.custom, this.seed});
  @override
  State<QuizGameScreen> createState() => _QuizGameScreenState();
}

enum _Phase { intro, loading, confirm, preparing, ready, question, result, error }

class _QuizGameScreenState extends State<QuizGameScreen> {
  final svc = QuizService.instance;
  late final QuizPlayback play = QuizPlayback(widget.controller);
  final _focus = FocusNode();

  _Phase phase = _Phase.intro;
  String? error;
  int prepDone = 0, prepTotal = 0;

  List<QuizQuestion> qs = [];
  final Map<QuizQuestion, SearchResult?> rows = {};
  final Map<QuizQuestion, QuizClip?> clips = {};
  bool srv = false, srvRanked = false;

  /// Compte anonyme: partie tenue hors classement (mig serveur 318), et le
  /// rang qu'elle OCCUPERAIT, demandé une fois la partie finie.
  bool srvShadow = false;
  int? shadowRank;
  ({int answered, int total, int correct, int points})? srvRun;

  int i = -1, points = 0;
  String marks = '';
  // Question en cours
  bool listening = false, revealed = false, judging = false, judgeFailed = false;
  String? chosen;
  int lastPts = 0;
  Map<String, dynamic>? fullItem;
  DateTime? t0;
  Timer? ticker, clipTimer;
  double remaining = 1;
  int _gen = 0; // une question chasse la précédente (await en vol)
  ({int n, int c, int p, int pct, String g})? summary;
  bool stored = false;

  bool get daily => widget.day != null && widget.custom == null;
  QuizCriteria? get custom => widget.custom;
  int get _rounds => custom?.n ?? kQuizRounds;
  int get _listen => custom?.d ?? kQuizListenS;
  int get _mb => custom?.mb ?? kQuizSizeMb;
  String get _key => quizCustomKey(widget.seed ?? '', custom!);

  /// Sur mesure: octets connus et extraits de taille inconnue (annoncés avant de télécharger).
  int _bytes = 0, _unknown = 0;
  Completer<bool>? _go;

  /// Retour au formulaire, critères repris.
  void _editCriteria() {
    if (_go?.isCompleted == false) _go!.complete(false);
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => QuizCustomScreen(controller: widget.controller, initial: custom),
    ));
  }

  @override
  void dispose() {
    if (_go?.isCompleted == false) _go!.complete(false);
    ticker?.cancel();
    clipTimer?.cancel();
    _focus.dispose();
    play.exit();
    super.dispose();
  }

  Map<String, dynamic>? get _prev => daily ? svc.resultOf(widget.series, widget.day!) : null;

  String get _head {
    final l = context.l10n;
    if (custom != null) return '${l.quizCustom} · ${quizCriteriaLabel(l, custom!)}';
    return daily
        ? '${_seriesName(l, widget.series)} · ${l.quizDaily(quizDayNumber(widget.day!))}'
        : '${_seriesName(l, widget.series)} · ${l.quizFree}';
  }

  Future<void> _start() async {
    setState(() => phase = _Phase.loading);
    final gen = ++_gen;
    try {
      QuizServerDaily? sd;
      if (daily) sd = await svc.serverDaily(widget.series, widget.day!);
      if (sd != null) {
        qs = sd.questions;
        srv = true;
        srvRanked = sd.ranked;
      } else {
        final c = custom;
        final pool = (c != null ? (await svc.customPool(c)).items : await svc.pool(widget.series)).where((x) => quizFitsSize(x, _mb)).toList();
        final seed = c != null
            ? 'custom|${widget.seed}|${c.toParams()}'
            : daily
                ? '${widget.series}|${widget.day}'
                : 'free|${widget.series}|${DateTime.now().microsecondsSinceEpoch}';
        qs = quizBuildQuestions(pool, seed, rounds: (_rounds * 1.5).ceil(), kinds: c?.kinds);
      }
      // Tirage local (entraînement, sur mesure, ou jour sans série serveur):
      // même plafond que le web, sur ce qui sera VRAIMENT téléchargé — le
      // vivier n'a filtré que la taille du fichier, pas l'archive d'album ni
      // les compagnons.
      final heavy = <QuizQuestion>{};
      final bytes = <QuizQuestion, int?>{};
      await Future.wait(qs.map((q) async {
        final r = rows[q] = await quizRowOf(q).catchError((_) => null);
        if (srv || r == null) return;
        // Illisible par un navigateur: écartée ici aussi, pour que le même
        // tirage donne le même quiz sur le web (QuizPlayback.webPlayable).
        if (!await QuizPlayback.webPlayable(r)) {
          heavy.add(q);
          return;
        }
        final b = bytes[q] = await QuizPlayback.bytesOf(r);
        if (_mb > 0 && b != null && b > _mb * 1e6) heavy.add(q);
      }));
      if (!srv) qs = qs.where((q) => rows[q] != null && !heavy.contains(q)).take(_rounds).toList();
      _bytes = qs.fold<int>(0, (a, q) => a + (bytes[q] ?? 0));
      _unknown = qs.where((q) => bytes[q] == null).length;
    } catch (e) {
      if (!mounted || gen != _gen) return;
      setState(() {
        phase = _Phase.error;
        error = e.toString();
      });
      return;
    }
    if (!mounted || gen != _gen) return;
    if (qs.length < 3) {
      setState(() {
        phase = _Phase.error;
        error = context.l10n.quizTooFew;
      });
      return;
    }
    // Sur mesure: le poids TOTAL est annoncé, et on attend l'accord.
    if (custom != null) {
      final go = _go = Completer<bool>();
      setState(() => phase = _Phase.confirm);
      if (!await go.future || !mounted || gen != _gen) return;
    }
    // Tout est téléchargé AVANT la première question (trois à la fois).
    play.enter();
    setState(() {
      phase = _Phase.preparing;
      prepDone = 0;
      prepTotal = qs.length;
    });
    var next = 0;
    Future<void> worker() async {
      while (next < qs.length && mounted && gen == _gen) {
        final q = qs[next++];
        final r = rows[q];
        clips[q] = r == null ? null : await QuizPlayback.fetch(context, r);
        if (mounted) setState(() => prepDone++);
      }
    }

    await Future.wait([worker(), worker(), worker()]);
    if (!mounted || gen != _gen) return;
    // Série du serveur: une question injouable reste (l'ordre est imposé), elle partira vide.
    if (!srv) {
      qs = qs.where((q) => clips[q] != null).toList();
      if (qs.length < 3) {
        setState(() {
          phase = _Phase.error;
          error = context.l10n.quizTooFew;
        });
        return;
      }
    }
    // PAUSE: le téléchargement a pu durer (et finir pendant qu'on regardait
    // ailleurs) — la première question, et son chrono, ne partent qu'au geste.
    final go = _go = Completer<bool>();
    setState(() => phase = _Phase.ready);
    _focus.requestFocus();
    if (!await go.future || !mounted || gen != _gen) return;
    _ask();
  }

  Future<void> _ask() async {
    ticker?.cancel();
    clipTimer?.cancel();
    final gen = ++_gen;
    i++;
    if (i >= qs.length) return _finish();
    final q = qs[i];
    setState(() {
      phase = _Phase.question;
      listening = revealed = judging = judgeFailed = false;
      chosen = null;
      fullItem = null;
      remaining = 1;
    });
    _focus.requestFocus();
    final clip = clips[q];
    var ok = false;
    if (clip != null) {
      final row = rows[q];
      final known = (row?.durationMs ?? 0) / 1000;
      final cap = quizMaxStartFor(q.item);
      final dur = await play.load(clip, startFor: (engineDur) {
        var from = q.start != null ? q.start!.toDouble() : quizClipStart(known > 0 ? known : engineDur, q.trackPick, _listen, cap).toDouble();
        from = from < cap ? from : cap;
        if (engineDur > 0 && from > engineDur - 5) from = 0;
        return from;
      });
      if (!mounted || gen != _gen) return;
      ok = dur != null && await play.play();
    }
    if (!mounted || gen != _gen) return;
    if (!ok) return _skip(q, gen);
    t0 = DateTime.now();
    setState(() => listening = true);
    ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final s = DateTime.now().difference(t0!).inMilliseconds / 1000;
      if (!mounted) return;
      setState(() => remaining = (1 - s / _listen).clamp(0, 1));
      if (s >= _listen) _answer(null);
    });
  }

  /// Extrait injouable: ni juste ni faux — sauf série du serveur, qui exige
  /// une réponse par question, dans l'ordre: elle part vide (comptée fausse).
  Future<void> _skip(QuizQuestion q, int gen) async {
    final l = context.l10n;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.quizSkipped), duration: const Duration(seconds: 2)));
    if (srv) {
      final v = await _judged(q, null, _listen.toDouble());
      if (!mounted || gen != _gen) return;
      if (v?.run != null) srvRun = v!.run;
      if (v?.shadow == true) srvShadow = true;
      marks += '0';
    }
    _ask();
  }

  Future<QuizVerdict?> _judged(QuizQuestion q, String? choice, double secs) async {
    for (;;) {
      try {
        final v = await svc.answer(widget.series, widget.day!, q.idx, choice, secs, kQuizListenS);
        if (v != null) return v;
      } catch (e) {
        debugPrint('[quiz] answer: $e');
      }
      if (!mounted) return null;
      final retry = Completer<void>();
      setState(() {
        judgeFailed = true;
        _retry = retry;
      });
      await retry.future;
      if (!mounted) return null;
      setState(() => judgeFailed = false);
    }
  }

  Completer<void>? _retry;

  Future<void> _answer(String? choice) async {
    if (!listening || revealed || judging) return;
    ticker?.cancel();
    final q = qs[i], gen = _gen;
    final secs = DateTime.now().difference(t0!).inMilliseconds / 1000;
    // L'extrait dure le temps d'écoute, pas plus: répondre tôt le laisse finir, puis il se tait.
    final left = (_listen * 1000 - secs * 1000).round();
    clipTimer = Timer(Duration(milliseconds: left > 0 ? left : 0), () {
      if (mounted && gen == _gen) play.pause();
    });
    setState(() {
      listening = false;
      chosen = choice;
      judging = srv;
    });
    int? judgedPts;
    if (srv) {
      final v = await _judged(q, choice, secs);
      if (v == null || !mounted || gen != _gen) return;
      q.answer = v.answer;
      fullItem = v.fullItem;
      if (v.run != null) srvRun = v.run;
      if (v.ranked == false) srvRanked = false;
      if (v.shadow) srvShadow = true;
      if (!v.replay) judgedPts = v.points;
    }
    final ok = choice != null && choice == q.answer;
    final pts = judgedPts ?? quizPointsFor(ok, secs, _listen);
    setState(() {
      judging = false;
      revealed = true;
      lastPts = pts;
      marks += ok ? '1' : '0';
      points += pts;
    });
    _focus.requestFocus();
  }

  Future<void> _finish() async {
    ticker?.cancel();
    clipTimer?.cancel();
    final sum = quizSummarize(marks, points);
    var kept = (p: sum.p, c: sum.c, n: sum.n);
    final run = srvRun;
    if (run != null && run.total > 0) kept = (p: run.points, c: run.correct, n: run.total);
    var st = false;
    if (daily && sum.n > 0) st = await svc.record(widget.series, widget.day!, p: kept.p, c: kept.c, n: kept.n, g: sum.g);
    play.exit(); // la file de l'utilisateur revient, à l'arrêt
    if (!mounted) return;
    setState(() {
      summary = sum;
      stored = st;
      phase = _Phase.result;
    });
    if (st && srvShadow) {
      final b = await svc.board('day', widget.day!, widget.series, true);
      final me = b?['me'];
      if (mounted && me is Map && me['shadow'] == true && me['rank'] is num) {
        setState(() => shadowRank = (me['rank'] as num).toInt());
      }
    }
  }

  void _share(({int n, int c, int p, int pct, String g}) r) {
    final l = context.l10n;
    final text = 'Rewamp · ${l.quizTitle} — $_head\n${r.c}/${r.n} · ${r.p} ${l.quizPts}  ${quizGridOf(r.g)}'
        '${daily ? '\nhttps://rewamp.app/web/#/quiz/${widget.series}/${widget.day}' : custom != null ? '\n${quizShareUrl(_key)}' : ''}';
    unawaited(SharePlus.instance.share(ShareParams(text: text)));
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    // Écran « prêt »: Entrée / Espace lancent la première question.
    if (phase == _Phase.ready) {
      if (k != LogicalKeyboardKey.enter && k != LogicalKeyboardKey.space && k != LogicalKeyboardKey.numpadEnter) {
        return KeyEventResult.ignored;
      }
      if (_go?.isCompleted == false) _go!.complete(true);
      return KeyEventResult.handled;
    }
    if (phase != _Phase.question) return KeyEventResult.ignored;
    final n = [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3, LogicalKeyboardKey.digit4].indexOf(k);
    final np = [LogicalKeyboardKey.numpad1, LogicalKeyboardKey.numpad2, LogicalKeyboardKey.numpad3, LogicalKeyboardKey.numpad4].indexOf(k);
    final c = n >= 0 ? n : np;
    if (listening && c >= 0) {
      _answer(qs[i].choices[c]);
      return KeyEventResult.handled;
    }
    if (revealed && (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.numpadEnter)) {
      _ask();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        appBar: AppBar(title: Text(_head, overflow: TextOverflow.ellipsis)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(padding: const EdgeInsets.all(16), child: _body(l)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _big(String s, [Color? c]) => Text(s, style: Theme.of(context).textTheme.displaySmall?.copyWith(color: c), textAlign: TextAlign.center);

  Widget _body(AppLocalizations l) {
    final theme = Theme.of(context);
    switch (phase) {
      case _Phase.intro:
        final prev = _prev;
        return ListView(children: [
          const SizedBox(height: 24),
          if (prev != null) ...[
            _big('${_pctOf(prev)} %', _tone(_pctOf(prev))),
            const SizedBox(height: 8),
            Text('${l.quizScore((prev['c'] as num?)?.toInt() ?? 0, (prev['n'] as num?)?.toInt() ?? 0)} · ${prev['p'] ?? 0} ${l.quizPts}', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Center(child: _Pips('${prev['g'] ?? ''}', size: 14)),
            const SizedBox(height: 12),
            Text(l.quizAlreadyDone, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          ] else
            Text(l.quizRules(_rounds, _listen), textAlign: TextAlign.center),
          if (custom != null) ...[
            const SizedBox(height: 16),
            _QuizSaveBox(h: _key, defaultName: quizCriteriaLabel(l, custom!)),
          ],
          const SizedBox(height: 24),
          Center(
            child: FilledButton.icon(
              onPressed: _start,
              icon: const Icon(Icons.play_arrow),
              label: Text(prev != null ? l.quizPractice : l.quizStart),
            ),
          ),
          if (prev != null)
            Center(
              child: TextButton.icon(
                onPressed: () => _share((n: (prev['n'] as num).toInt(), c: (prev['c'] as num).toInt(), p: (prev['p'] as num?)?.toInt() ?? 0, pct: _pctOf(prev), g: '${prev['g'] ?? ''}')),
                icon: const Icon(Icons.share, size: 18),
                label: Text(l.quizShare),
              ),
            ),
        ]);
      case _Phase.loading:
        return const Center(child: CircularProgressIndicator());
      case _Phase.confirm:
        final mb = NumberFormat.decimalPatternDigits(locale: Localizations.localeOf(context).toLanguageTag(), decimalDigits: 1).format(_bytes / 1e6);
        return ListView(children: [
          const SizedBox(height: 24),
          _big('$mb ${l.quizMbUnit}'),
          const SizedBox(height: 12),
          Text(l.quizSizeConfirm(qs.length, mb), textAlign: TextAlign.center),
          if (_unknown > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.quizSizeUnknown(_unknown), textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            ),
          const SizedBox(height: 24),
          Center(
            child: FilledButton.icon(onPressed: () => _go?.complete(true), icon: const Icon(Icons.play_arrow), label: Text(l.quizStart)),
          ),
          Center(child: TextButton(onPressed: _editCriteria, child: Text(l.quizEditCriteria))),
        ]);
      case _Phase.error:
        return Center(child: Text(error ?? '', textAlign: TextAlign.center));
      case _Phase.preparing:
        return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(l.quizPreparing),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: prepTotal > 0 ? prepDone / prepTotal : null),
          const SizedBox(height: 8),
          Text('$prepDone / $prepTotal', style: theme.textTheme.bodySmall),
        ]);
      case _Phase.ready:
        return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(l.quizReady, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const ValueKey('quiz-go'),
            onPressed: () {
              if (_go?.isCompleted == false) _go!.complete(true);
            },
            icon: const Icon(Icons.play_arrow),
            label: Text(l.quizStart),
          ),
        ]);
      case _Phase.question:
        return _question(l);
      case _Phase.result:
        final s = summary!;
        final note = !daily || !stored
            ? (daily ? l.quizPracticeNote : '')
            : srvShadow && shadowRank != null
                ? l.quizShadowRank(shadowRank!)
                // Un appareil sans e-mail a un jeton lui aussi: c'est l'E-MAIL
                // qui ouvre le classement, pas le jeton.
                : srvShadow || !UserSettings.instance.hasAuthToken
                    ? l.quizSignInBoard
                    : srv && srvRanked
                        ? l.quizRankedNote
                        : l.quizUnranked;
        return ListView(children: [
          const SizedBox(height: 24),
          _big('${s.pct} %', _tone(s.pct)),
          const SizedBox(height: 8),
          Text('${l.quizScore(s.c, s.n)} · ${s.p} ${l.quizPts}', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Center(child: _Pips(s.g, size: 14)),
          if (note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(note, textAlign: TextAlign.center, style: theme.textTheme.bodySmall)),
          const SizedBox(height: 24),
          Center(child: FilledButton.icon(onPressed: () => _share(s), icon: const Icon(Icons.share), label: Text(l.quizShare))),
          if (custom != null) ...[
            const SizedBox(height: 12),
            _QuizSaveBox(h: _key, defaultName: quizCriteriaLabel(l, custom!)),
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                  builder: (_) => QuizGameScreen(controller: widget.controller, series: 'custom', custom: custom, seed: quizNewSeed()),
                )),
                icon: const Icon(Icons.casino_outlined, size: 18),
                label: Text(l.quizAnother),
              ),
            ),
            Center(child: TextButton(onPressed: _editCriteria, child: Text(l.quizEditCriteria))),
          ] else
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                  builder: (_) => QuizGameScreen(controller: widget.controller, series: widget.series),
                )),
                icon: const Icon(Icons.casino_outlined, size: 18),
                label: Text(l.quizFree),
              ),
            ),
          Center(child: TextButton(onPressed: () => Navigator.of(context).maybePop(), child: Text(l.quizAllSeries))),
        ]);
    }
  }

  Widget _question(AppLocalizations l) {
    final theme = Theme.of(context);
    final q = qs[i];
    return ListView(children: [
      Row(children: [
        Text('${i + 1} / ${qs.length}', style: theme.textTheme.titleSmall),
        const Spacer(),
        Text('$points ${l.quizPts}', style: theme.textTheme.titleSmall),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        height: 72,
        child: Center(
          child: Icon(listening ? Icons.graphic_eq : Icons.hourglass_empty, size: 56, color: theme.colorScheme.primary.withValues(alpha: listening ? 1 : .4)),
        ),
      ),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(minHeight: 6, value: listening || revealed || judging ? remaining : null),
      ),
      const SizedBox(height: 16),
      Text(_askText(l, q.kind), style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      for (var k = 0; k < q.choices.length; k++) _choice(k, q),
      const SizedBox(height: 12),
      if (judging && !judgeFailed) const Center(child: CircularProgressIndicator()),
      if (judgeFailed) ...[
        Text(l.quizJudgeFail, textAlign: TextAlign.center),
        Center(child: TextButton(onPressed: () => _retry?.complete(), child: Text(l.quizRetry))),
      ],
      if (revealed) _reveal(l, q),
    ]);
  }

  Widget _choice(int k, QuizQuestion q) {
    final theme = Theme.of(context);
    final c = q.choices[k];
    Color? bg, fg;
    if (revealed) {
      if (c == q.answer) {
        bg = const Color(0xFF34C759);
        fg = Colors.white;
      } else if (c == chosen) {
        bg = const Color(0xFFE5484D);
        fg = Colors.white;
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg,
          disabledForegroundColor: fg,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          alignment: AlignmentDirectional.centerStart,
        ),
        onPressed: listening ? () => _answer(c) : null,
        child: Row(children: [
          Container(
            width: 24,
            alignment: Alignment.center,
            child: Text('${k + 1}', style: theme.textTheme.labelSmall?.copyWith(color: fg)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(c, maxLines: 2, overflow: TextOverflow.ellipsis)),
        ]),
      ),
    );
  }

  Widget _reveal(AppLocalizations l, QuizQuestion q) {
    final theme = Theme.of(context);
    final ok = chosen != null && chosen == q.answer;
    final row = rows[q];
    final full = fullItem != null ? RewampDb.popularRowToResult(fullItem!) : null;
    final title = row?.displayTitle ?? full?.displayTitle ?? '';
    final artist = (row?.artistLabel.isNotEmpty ?? false) ? row!.artistLabel : (full?.artistLabel ?? '');
    final album = row?.album ?? (q.item['item_type'] == 'album' ? full?.displayTitle : full?.album);
    final sub = [artist, if (album != null && album != title) album, row?.platform ?? full?.platform ?? '']
        .where((s) => s.isNotEmpty)
        .join(' · ');
    final last = i + 1 >= qs.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(
        ok ? l.quizRight(lastPts) : (chosen == null ? l.quizTimeUp : l.quizWrong),
        textAlign: TextAlign.center,
        style: theme.textTheme.titleMedium?.copyWith(color: ok ? const Color(0xFF34C759) : const Color(0xFFE5484D)),
      ),
      const SizedBox(height: 8),
      Row(children: [
        RailArtwork(
          url: row?.artworkUrl ?? full?.artworkUrl,
          artist: artist,
          album: album,
          formatHint: row?.formatExt,
          platformName: row?.platform,
          size: 56,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: theme.textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (sub.isNotEmpty) Text(sub, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ]),
      const SizedBox(height: 12),
      FilledButton(onPressed: _ask, child: Text(last ? l.quizSeeResult : l.quizNext)),
    ]);
  }
}
