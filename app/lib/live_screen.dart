import 'dart:async';

import 'package:flutter/material.dart';

import 'l10n.dart';
import 'live_service.dart';
import 'load_error.dart';
import 'rewamp_db.dart';
import 'shell_insets.dart';
import 'song_tile.dart';
import 'user_settings.dart';

/// « En direct »: ce qui s'écoute sur Rewamp maintenant et plus tôt
/// aujourd'hui, toutes plateformes (mig serveur 306; même page que `#/live`
/// du web).
///
/// Le serveur ne rend AUCUNE heure d'écoute, seulement une TRANCHE (`now` /
/// `hour` / `today`); le SEUIL d'auditeurs sous lequel rien n'est publié est
/// au serveur (docs/live_threshold_proposal.md), l'écran ne le cite nulle
/// part. Dans une tranche, l'ordre est celui du nombre
/// d'écoutes et on ne le retouche pas. Un même morceau peut figurer dans
/// `hour` ET `today`. Rafraîchi toutes les 60 s tant que l'écran est monté.
class LiveScreen extends StatefulWidget {
  final Future<void> Function(BuildContext, SearchResult) onTap;
  const LiveScreen({super.key, required this.onTap});

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

const _kBuckets = ['now', 'hour', 'today'];

class _LiveItem {
  final SearchResult row;
  final LiveFeedRow feed;
  const _LiveItem(this.row, this.feed);
}

class _LiveScreenState extends State<LiveScreen> {
  Map<String, List<_LiveItem>>? _byBucket;
  final _entries = <String, SearchResult>{};
  Object? _error;
  bool _unavailable = false;
  Timer? _refresh;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _refresh = Timer.periodic(const Duration(seconds: 60), (_) => _load());
    LiveService.instance.addListener(_onCounts);
    UserSettings.instance.addListener(_onCounts);
  }

  @override
  void dispose() {
    _refresh?.cancel();
    LiveService.instance.removeListener(_onCounts);
    UserSettings.instance.removeListener(_onCounts);
    super.dispose();
  }

  void _onCounts() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final seq = ++_seq;
    try {
      final rows = await RewampDb.liveFeed(
          limit: 60, sid: LiveService.instance.sid);
      // Seules les fiches INCONNUES sont demandées: l'écran se rafraîchit
      // toutes les 60 s, et getSongEntries rend des null sur un appel raté
      // (limiteur de l'API, réseau) — tout redemander remplaçait la liste par
      // du vide au premier échec. Un null n'est jamais mémorisé.
      String keyOf(LiveFeedRow r) => '${r.songId}|${r.subsongIndex}';
      final missing = [
        for (final r in rows)
          if (!_entries.containsKey(keyOf(r))) r,
      ];
      if (missing.isNotEmpty) {
        final got = await RewampDb.getSongEntries([
          for (final r in missing)
            (songId: r.songId, subsongIndex: r.subsongIndex,
                fileName: null, entryRank: null),
        ]);
        for (var i = 0; i < missing.length && i < got.length; i++) {
          if (got[i] case final e?) _entries[keyOf(missing[i])] = e;
        }
      }
      if (!mounted || seq != _seq) return;
      final found = [for (final r in rows) _entries[keyOf(r)]];
      // Le flux a des morceaux mais AUCUNE fiche: appel échoué, pas « rien à
      // afficher ». Ce qui est déjà à l'écran y reste.
      if (rows.isNotEmpty && !found.any((e) => e != null)) {
        if (_byBucket == null) setState(() => _error = 'unavailable');
        return;
      }
      final by = {for (final b in _kBuckets) b: <_LiveItem>[]};
      for (var i = 0; i < rows.length && i < found.length; i++) {
        final row = found[i];
        if (row == null) continue;
        by[rows[i].bucket]?.add(_LiveItem(row, rows[i]));
      }
      setState(() {
        _byBucket = by;
        _error = null;
      });
    } on RewampRpcException catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        if (e.statusCode == 404) {
          _unavailable = true;
          _refresh?.cancel();
        } else {
          _error = e;
        }
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      // Une page déjà affichée le reste: seule la première charge montre
      // l'erreur.
      if (_byBucket == null) setState(() => _error = e);
    }
  }

  String _bucketLabel(BuildContext context, String b) {
    final l10n = context.l10n;
    return switch (b) {
      'now'  => l10n.liveBucketNow,
      'hour' => l10n.liveBucketHour,
      _      => l10n.liveBucketToday,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final c = LiveService.instance.counts;

    final header = <Widget>[
      if (c != null)
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
          child: Text(
            '${l10n.liveSubOnline(c.online)} · '
            '${l10n.liveSubListening(c.listening)}'
            // Le compteur NOUS inclut, la liste non (le serveur retire
            // l'appelant): le dire, sinon « 1 en écoute » suivi de rien se
            // lit comme un morceau manquant.
            '${LiveService.instance.announcing && c.listening > 0 ? ' (${c.listening == 1 ? l10n.liveOnlyYou : l10n.liveIncludingYou})' : ''}',
            style: tt.bodyMedium,
          ),
        ),
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 0),
        child: Text(l10n.livePrivacy,
            style: tt.bodySmall?.copyWith(color: cs.outline)),
      ),
    ];

    Widget body;
    if (_unavailable) {
      body = Center(child: Text(l10n.liveUnavailable,
          style: TextStyle(color: cs.outline)));
    } else if (_error != null && _byBucket == null) {
      body = Center(child: LoadErrorView(error: _error!, onRetry: () {
        setState(() => _error = null);
        _load();
      }));
    } else if (_byBucket == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final by = _byBucket!;
      final empty = by.values.every((l) => l.isEmpty);
      body = ListView(
        padding: shellInset(context, EdgeInsets.zero),
        children: [
          ...header,
          if (empty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.liveEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.outline)),
            ),
          for (final b in _kBuckets)
            if (by[b]!.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 4),
                child: Text(_bucketLabel(context, b),
                    style: tt.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ),
              for (final it in by[b]!) _row(context, b, it),
            ],
          const Divider(height: 32, indent: 16, endIndent: 16),
          SwitchListTile(
            title: Text(l10n.settingsShareListeningTitle),
            subtitle: Text(l10n.settingsShareListeningSubtitle),
            value: UserSettings.instance.shareListening,
            onChanged: (v) => UserSettings.instance.shareListening = v,
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.liveTitle)),
      body: RefreshIndicator(onRefresh: _load, child: body),
    );
  }

  Widget _row(BuildContext context, String bucket, _LiveItem it) {
    final l10n = context.l10n;
    final n = bucket == 'now' ? it.feed.listening : it.feed.plays;
    final note = bucket == 'now'
        ? l10n.liveNListening(n)
        : (n > 1 ? l10n.liveNPlays(n) : '');
    return Row(children: [
      Expanded(
        child: SongTile(
          result: it.row,
          onTap: widget.onTap,
          albumRowsAllowed: false,
        ),
      ),
      if (note.isNotEmpty)
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 16),
          child: Text(note,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline)),
        ),
    ]);
  }
}

/// La pastille « ● 12 en ligne » de l'accueil. Masquée tant qu'aucun battement
/// n'a répondu (ou que le serveur n'a pas la fonction). Point vert quand
/// quelqu'un écoute.
class LivePill extends StatelessWidget {
  final VoidCallback onTap;
  const LivePill({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LiveService.instance,
      builder: (context, _) {
        final c = LiveService.instance.counts;
        if (c == null) return const SizedBox.shrink();
        final cs = Theme.of(context).colorScheme;
        return ActionChip(
          avatar: Icon(Icons.circle, size: 10,
              color: c.listening > 0 ? Colors.green : cs.outline),
          label: Text(context.l10n.livePill(c.online)),
          onPressed: onTap,
          visualDensity: VisualDensity.compact,
          // Posée sur la ligne de titre de l'accueil (Stack qui rogne): pas de
          // zone de toucher étendue à 48 px, qui dépasserait la ligne.
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        );
      },
    );
  }
}
