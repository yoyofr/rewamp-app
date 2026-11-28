part of 'stats_screen.dart';

// Les « insights » de l'écran Stats: rendu de [StatsInsights]
// (stats_insights.dart, où tout se CALCULE). Une `part` de stats_screen.dart
// pour partager ses briques privées (_StatCard, _PlainHeader, _KeyRow,
// _fmtListen) — même aspect que le reste de l'écran, rien à dupliquer.
//
// Jours, heures et dates passent par `intl`: aucun nom de jour ni format
// d'heure dans les ARB (19 langues, 12 h / 24 h selon la locale).

/// Variation en pourcentage, signée; null quand il n'y a rien à quoi comparer.
String? _deltaPct(int cur, int prev) {
  if (prev <= 0) return null;
  final pct = ((cur - prev) * 100 / prev).round();
  return '${pct > 0 ? '+' : ''}$pct %';
}

/// Nom d'affichage d'une plateforme cliente (`X-Rewamp-Client`): des noms de
/// produits, les mêmes dans toutes les langues.
String _deviceName(String client) => switch (client) {
      'ios' => 'iOS',
      'android' => 'Android',
      'macos' => 'macOS',
      'windows' => 'Windows',
      'linux' => 'Linux',
      'web' => 'Web',
      _ => client,
    };

String _pct(double share) => '${(share * 100).round()} %';

/// Durée d'UNE écoute: « 2:41 ».
String _fmtPlay(int ms) {
  final s = ms ~/ 1000;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

List<Widget> _insightSections(
    BuildContext context, StatsInsights s, ColorScheme cs,
    {bool merged = false, OnPlayLocalAlbum? onPlay}) {
  if (s.plays == 0) return const [];
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).toLanguageTag();
  final tt = Theme.of(context).textTheme;
  // Le 1er janvier 2024 est un LUNDI: un point d'ancrage pour nommer les jours.
  String weekday(int w, {bool short = false}) =>
      (short ? DateFormat.E(locale) : DateFormat.EEEE(locale))
          .format(DateTime(2024, 1, 1 + w));
  String hour(int h) => DateFormat.j(locale).format(DateTime(2024, 1, 1, h));

  Widget row(List<Widget> cards) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
        child: Row(children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            cards[i],
          ],
        ]),
      );
  Widget caption(String text) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 0),
        child: Text(text,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
      );

  final out = <Widget>[];

  // ── Par rapport à la période précédente ────────────────────────────────
  final p = s.previous;
  if (p != null && p.plays > 0) {
    final deltas = [
      (l10n.statsPlaysLabel, _deltaPct(s.plays, p.plays)),
      (l10n.statsListenTime, _deltaPct(s.ms, p.ms)),
      (l10n.statsTracksLabel, _deltaPct(s.tracks, p.tracks)),
    ];
    out
      ..add(row([
        for (final (label, v) in deltas)
          _StatCard(label: label, value: v ?? '—', cs: cs),
      ]))
      ..add(caption(l10n.statsVsPrevious));
  }

  // ── Rythme d'écoute ────────────────────────────────────────────────────
  out
    ..add(_PlainHeader(title: l10n.statsRhythm))
    ..add(Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 0),
      child: _Heatmap(
        heat: s.heat,
        cs: cs,
        dayLabel: (w) => weekday(w, short: true),
        hourLabel: hour,
      ),
    ));
  if (s.favHour != null && s.favWeekday != null) {
    out.add(row([
      _StatCard(label: l10n.statsFavHour, value: hour(s.favHour!), cs: cs),
      _StatCard(label: l10n.statsFavDay, value: weekday(s.favWeekday!), cs: cs),
    ]));
  }
  out.add(row([
    _StatCard(
        label: l10n.statsStreakCurrent,
        value: l10n.statsDayCount(s.currentStreak),
        cs: cs),
    _StatCard(
        label: l10n.statsStreakLongest,
        value: l10n.statsDayCount(s.longestStreak),
        cs: cs),
  ]));
  final rd = s.recordDay;
  if (rd != null) {
    out.add(ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: Icon(Icons.emoji_events_outlined, color: cs.primary),
      title: Text(l10n.statsRecordDay),
      subtitle: Text(DateFormat.yMMMMd(locale).format(rd)),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(l10n.statsPlays(s.recordPlays),
              style: tt.titleSmall
                  ?.copyWith(color: cs.primary, fontWeight: FontWeight.bold)),
          if (s.recordMs >= 60000)
            Text(_fmtListen(s.recordMs),
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        ],
      ),
    ));
  }

  // ── Découvertes (seulement sur une période qui a un début) ─────────────
  if (s.newTracks != null) {
    out
      ..add(_PlainHeader(title: l10n.statsDiscovery))
      ..add(row([
        _StatCard(label: l10n.statsNewTracks, value: '${s.newTracks}', cs: cs),
        _StatCard(
            label: l10n.statsNewArtists, value: '${s.newArtists}', cs: cs),
        _StatCard(label: l10n.statsNewAlbums, value: '${s.newAlbums}', cs: cs),
      ]));
    final share = s.discoveryShare;
    if (share != null) {
      out.add(_ShareBar(label: l10n.statsDiscoveryShare, share: share, cs: cs));
    }
  }

  // ── Par plateforme ─────────────────────────────────────────────────────
  if (s.platforms.isNotEmpty) {
    out.add(_PlainHeader(title: l10n.statsByPlatform));
    for (var i = 0; i < s.platforms.length; i++) {
      final k = s.platforms[i];
      out.add(_KeyRow(
          rank: i + 1,
          stat: KeyStat(k.key, k.plays, k.ms),
          cs: cs,
          onTap: () => _openPlatform(context, k.key)));
    }
  }

  // ── Par époque (décennie de SORTIE des morceaux) ───────────────────────
  if (s.decades.isNotEmpty) {
    out.add(_PlainHeader(title: l10n.statsByEra));
    for (final k in s.decades) {
      final y = int.parse(k.key);
      out.add(_KeyRow(
          rank: null,
          // « 1980–1989 »: des années, rien à traduire.
          stat: KeyStat('$y–${y + 9}', k.plays, k.ms),
          cs: cs,
          onTap: () => _openDecade(context, y)));
    }
  }

  // ── Groupes demoscene (fiche catalogue du compte) ──────────────────────
  if (s.groups.isNotEmpty) {
    out.add(_PlainHeader(title: l10n.searchCategoryGroup));
    for (var i = 0; i < s.groups.length; i++) {
      final k = s.groups[i];
      out.add(_KeyRow(
          rank: i + 1,
          stat: KeyStat(k.key, k.plays, k.ms),
          cs: cs,
          onTap: globalOnOpenGroup == null
              ? null
              : () => globalOnOpenGroup!(k.key)));
    }
  }

  // ── Morceaux primés en compétition ─────────────────────────────────────
  final awarded = s.podium[0] + s.podium[1] + s.podium[2];
  if (awarded > 0) {
    out
      ..add(_PlainHeader(title: l10n.podiumBrowserTitle))
      ..add(row([
        _StatCard(
            label: l10n.podiumFirst,
            value: '${s.podium[0]}',
            cs: cs,
            onTap: () => _openPodium(context, 1, l10n.podiumFirst)),
        _StatCard(
            label: l10n.podiumSecond,
            value: '${s.podium[1]}',
            cs: cs,
            onTap: () => _openPodium(context, 2, l10n.podiumSecond)),
        _StatCard(
            label: l10n.podiumThird,
            value: '${s.podium[2]}',
            cs: cs,
            onTap: () => _openPodium(context, 3, l10n.podiumThird)),
      ]))
      ..add(_ShareBar(
          label: l10n.statsPodiumPlays, share: awarded / s.plays, cs: cs));
  }

  // ── Par appareil (quand le serveur le rend) ────────────────────────────
  if (s.clients.isNotEmpty) {
    out.add(_PlainHeader(title: l10n.statsByDevice));
    for (var i = 0; i < s.clients.length; i++) {
      final k = s.clients[i];
      out.add(_KeyRow(
          rank: i + 1,
          stat: KeyStat(_deviceName(k.key), k.plays, k.ms),
          cs: cs));
    }
  }

  // ── Façon d'écouter ────────────────────────────────────────────────────
  final habits = <Widget>[
    if (s.avgPlayMs > 0)
      _StatCard(label: l10n.statsAvgPlay, value: _fmtPlay(s.avgPlayMs), cs: cs),
    // Un pourcentage sur trois écoutes ne dit rien.
    if (s.knownCompletion >= 5)
      _StatCard(
          label: l10n.statsCompleted,
          value: _pct(s.completed / s.knownCompletion),
          cs: cs),
  ];
  if (habits.isNotEmpty || s.top10Share != null) {
    out.add(_PlainHeader(title: l10n.statsHabits));
    if (habits.isNotEmpty) out.add(row(habits));
    final top = s.top10Share;
    // Avec dix artistes ou moins, le top 10 est tout le monde.
    if (top != null && s.artists > 10) {
      out.add(_ShareBar(label: l10n.statsTop10Share, share: top, cs: cs));
    }
  }

  // ── En boucle ──────────────────────────────────────────────────────────
  if (s.loops.isNotEmpty) {
    out.add(_PlainHeader(title: l10n.statsOnRepeat));
    for (final l in s.loops) {
      final sub = [
        if ((l.artist ?? '').isNotEmpty) l.artist!,
        DateFormat.MMMd(locale).format(l.day),
      ].join(' · ');
      out.add(ListTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        title: ScrollingText(text: l.title),
        subtitle: Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: l.k.isEmpty
            ? null
            : () => _playStatKey(context, l.k, merged: merged, onPlay: onPlay),
        trailing: Text('× ${l.count}',
            style: tt.titleSmall
                ?.copyWith(color: cs.primary, fontWeight: FontWeight.bold)),
      ));
    }
  }
  return out;
}

/// Une part (0..1) en barre, avec son pourcentage.
class _ShareBar extends StatelessWidget {
  final String label;
  final double share;
  final ColorScheme cs;
  const _ShareBar({required this.label, required this.share, required this.cs});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
          Text(_pct(share),
              style: tt.titleSmall
                  ?.copyWith(color: cs.primary, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: share.clamp(0.0, 1.0),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
          color: cs.primary,
          backgroundColor: cs.surfaceContainerHighest,
        ),
      ]),
    );
  }
}

/// Grille 7 jours × 24 heures: plus la case est pleine, plus on écoute à ce
/// moment-là. Les jours en lignes (lundi en haut), les heures en colonnes.
class _Heatmap extends StatelessWidget {
  final List<List<int>> heat;
  final ColorScheme cs;
  final String Function(int weekday) dayLabel;
  final String Function(int hour) hourLabel;
  const _Heatmap({
    required this.heat,
    required this.cs,
    required this.dayLabel,
    required this.hourLabel,
  });

  static const double _kRow = 14;
  static const double _kLabelW = 34;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context)
        .textTheme
        .labelSmall
        ?.copyWith(color: cs.onSurfaceVariant, fontSize: 10);
    var max = 0;
    for (final r in heat) {
      for (final v in r) {
        if (v > max) max = v;
      }
    }
    return Column(children: [
      for (var w = 0; w < 7; w++)
        SizedBox(
          height: _kRow,
          child: Row(children: [
            SizedBox(
                width: _kLabelW,
                child: Text(dayLabel(w),
                    maxLines: 1, overflow: TextOverflow.clip, style: small)),
            Expanded(
              // Les heures se lisent de gauche à droite dans toutes les langues.
              child: ltrMedia(
                Row(children: [
                  for (var h = 0; h < 24; h++)
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: heat[w][h] == 0 || max == 0
                              ? cs.surfaceContainerHighest
                                  .withValues(alpha: 0.5)
                              : cs.primary.withValues(
                                  alpha: 0.25 + 0.75 * heat[w][h] / max),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
          ]),
        ),
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(children: [
          const SizedBox(width: _kLabelW),
          Expanded(
            child: ltrMedia(
              Row(children: [
                for (final h in const [0, 6, 12, 18])
                  Expanded(child: Text(hourLabel(h), style: small)),
              ]),
            ),
          ),
        ]),
      ),
    ]);
  }
}
