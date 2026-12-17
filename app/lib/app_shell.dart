import 'dart:async';
import 'dart:ui' as ui show lerpDouble;
import 'dart:math' as math show max, min;
import 'dart:math' show Random;
import 'dart:ui';

import 'dart:io';
import 'dart:typed_data' show Uint8List;

import 'tv_focus.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kReleaseMode, listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:path/path.dart' as p;
import 'package:rewamp_audio/rewamp_audio.dart';
import 'app_snack.dart';
import 'fm_bank_manager.dart';
import 'formats.dart' show kDosMidiExts;
import 'fm_bank_screen.dart' show importFmBanks;
import 'frame_stats.dart';
import 'onboarding.dart';
import 'load_error.dart';
import 'network_status.dart';
import 'l10n.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'local_tab_screen.dart';
import 'drop_order.dart';
import 'cli_options.dart';
import 'local_open.dart';
import 'preset_manager.dart';
import 'preset_screen.dart';
import 'local_db.dart';
import 'min_subsong.dart';
import 'live_service.dart';
import 'session_handoff.dart';
import 'player_controller.dart' show PlayerController, QueueEntry;
import 'queue_persistence.dart';
import 'autoplay.dart';
import 'sleep_timer.dart';
import 'library_identity.dart' show LibraryRoots;
import 'library_presence.dart' show presentPaths;
import 'list_station.dart';
import 'local_roots.dart' show LocalRoots;
import 'queue_shuffle.dart';
import 'transport_log.dart';
import 'media_session.dart';
import 'carplay.dart';
import 'glass_chrome.dart';
import 'mini_player.dart';
import 'mini_window.dart';
import 'mini_window_player.dart';
import 'download_banner.dart';
import 'portable_path.dart' show joinPortable;
import 'local_ops.dart';
import 'download_cancel.dart';
import 'document_portal.dart';
import 'download_manager.dart';
import 'download_queue_screen.dart';
import 'play_start.dart';
import 'player_screen.dart' show PlayerScreen, PlayerViewRequests, QueuePanel;
import 'playlist_picker.dart' show showAddToPlaylistSheet, trackIdsForRecords, trackIdsForResults;
import 'album_detail_screen.dart';
import 'competition_screen.dart' show globalOnPlayOnlineSong;
import 'home_refresh.dart';
import 'sync_service.dart';
import 'folder_picker.dart';
import 'app_shortcuts.dart';
import 'picker_memory.dart' show PickerMemory, PickerSlot, pickAnyFilePaths;
import 'home_screen.dart';
import 'opened_files.dart';
import 'search_screen.dart';
import 'container_subsong_screen.dart';
import 'track_options_sheet.dart'
    show playChoiceFor, globalOnQueueAdd, globalOnAlbumQueueAdd, globalOnPlayAlbum,
         globalOnNavigateTag, globalOnOpenGroup,
         globalOnNavigateAlbum, globalOnNavigateArtist, globalOnOpenSubsongs,
         globalOnOpenSubsongsForTrack,
         globalOnStartFeaturedRadio, globalOnPlayNowSong, globalOnPlayNowAlbum,
         globalOnLocalQueueAdd, globalQueueHasContent,
         showPlayChoiceSheet, PlayChoice;
import 'library_screen.dart';
import 'settings_screen.dart';
import 'help_screen.dart';
import 'stats_screen.dart';
import 'production_screen.dart';
import 'rewamp_db.dart';
import 'uade_info.dart';
import 'shell_tabs.dart';
import 'quiz_playback.dart' show quizEnterHook, quizExitHook;
import 'quiz_nudge.dart' show quizOpenHook;
import 'quiz_screen.dart';
import 'user_settings.dart';
import 'font_fallback.dart';

/// Plafond de la file: un « tout lire » peut viser des milliers de lignes.
/// Appliqué aux chemins de démarrage (_startAlbumQueue, _startLocalTrackQueue)
/// ET d'ajout (_onAlbumQueueAdd, _onLocalTracksQueueAdd) — jamais en silence
/// (règle des caps annoncés): le plafonnement se dit par un AppSnack
/// `queueLimitReached`. 5000 = le plafond d'une PLAYLIST côté serveur
/// (`playlist item limit reached (5000)`): une playlist pleine doit se lire
/// entière (2000 jusqu'au 2026-12-08, qui la coupait). Le plus gros album du
/// catalogue fait 1184 pistes (Wario Ware Inc, modland, 2026-08-27).
/// Coût mesuré: l'instantané de la file pèse ~700 octets par entrée, soit
/// 3,5 Mo et ~18 ms d'encodage sur un Mac à 5000 — d'où l'écriture GROUPÉE
/// de [_AppShellState._persistQueue].
const int kQueueLimit = 5000;

/// Plugin name to pin for a .mid, from the « Synthé MIDI » setting — null =
/// no pin (auto). Pure so it can be tested without the native engine.
String? preferredMidiPluginFor(String midiSynth) => switch (midiSynth) {
      'soundfont' => 'fluidlite',
      'mt32'      => 'mt32',
      'opl3'      => 'adlmidi',
      'opn2'      => 'opnmidi',
      _           => null,
    };

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

// ── Unified queue item ────────────────────────────────────────────────────────

sealed class _QueueItem {
  // Monotonic creation order — the "proper" (non-shuffled) queue position.
  // Shuffle physically reorders _queue; disabling it re-sorts by this.
  // Not final: a MANUAL reorder renumbers the queue so the arrangement the user
  // just made becomes the natural one. Otherwise turning shuffle off would
  // re-sort by the original seq and silently throw that arrangement away.
  int seq;

  /// Identity, as opposed to [seq] which is an ORDER and gets renumbered.
  /// Never reused, never rewritten: it is what the queue rows key their widgets
  /// on, and a key that moves with the position is exactly the bug that left a
  /// deleted row's red background sitting on the track that took its place.
  static int _nextUid = 0;
  final int uid = _nextUid++;

  /// Posée par la lecture automatique (∞), jamais par un geste. Mutable: une
  /// entrée restaurée d'un instantané la reprend après construction.
  bool autoplay = false;

  /// Posée par une radio (série de l'accueil, radio d'une liste). Même règle.
  bool radio = false;

  /// Une entrée qui en REMPLACE une autre (sous-chansons dépliées à
  /// l'arrivée, source rafraîchie, morceau remplacé côté serveur) garde son
  /// ORIGINE: sans ça le glyphe ∞ ou radio disparaissait en cours de route.
  T inheritOrigin<T extends _QueueItem>(T to) => to
    ..autoplay = autoplay
    ..radio = radio;

  _QueueItem(this.seq);
  String get title;
  String? get artist;
}

final class _OnlineItem extends _QueueItem {
  final SearchResult result;
  // A stand-in for a multi-subsong UADE file we chose NOT to probe upfront (it
  // would mean downloading the whole module just to count its subtunes). When
  // this entry is actually reached, _playAt probes the now-downloaded file and
  // splices the real subsongs into the queue. Non-UADE / already-expanded rows
  // leave this false. Mutable: cleared once expanded.
  bool deferExpand;
  _OnlineItem(this.result, int seq, {this.deferExpand = false}) : super(seq);
  @override String  get title  => result.displayTitle;
  @override String? get artist => result.artistLabel.isEmpty ? null : result.artistLabel;
}

final class _LocalItem extends _QueueItem {
  final TrackRecord track;
  _LocalItem(this.track, int seq) : super(seq);
  @override String  get title  => track.displayTitle;
  @override String? get artist => track.artist;
}

// ─────────────────────────────────────────────────────────────────────────────

class _AppShellState extends State<AppShell>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  late final PlayerController _controller;

  // ── Reprendre sur cet appareil (session_handoff.dart) ──────────────────────
  Timer? _handoffBeat;
  String _handoffKey = '';
  bool _handoffWasPlaying = false;

  /// Publie au changement de piste et à la pause (la position à jour).
  void _onHandoffState() {
    final playing = _controller.isPlaying;
    final key = '${_controller.currentOnlineId}|${_controller.subsongIdx}';
    if (playing && key != _handoffKey) {
      _handoffKey = key;
      SessionHandoff.instance.publishSoon();
    } else if (_handoffWasPlaying && !playing && _controller.hasFile) {
      _handoffPaused = true;
      SessionHandoff.instance.publishSoon(const Duration(milliseconds: 1500));
    }
    _handoffWasPlaying = playing;
  }

  /// Vrai le temps d'UNE publication après une pause: hors de ce cas, seule
  /// une file qui JOUE est publiée (la file restaurée au lancement ne l'est pas).
  bool _handoffPaused = false;

  /// La file en cours → session: une fenêtre autour de la piste, catalogue
  /// seulement (un fichier local n'a pas d'uuid et ne voyage pas).
  HandoffSession? _handoffSnapshot(String deviceId, String deviceName) {
    final paused = _handoffPaused;
    _handoffPaused = false;
    if (!_controller.isPlaying && !paused) return null;
    if (_queueIdx < 0 || _queueIdx >= _queue.length) return null;
    HandoffItem? itemOf(_QueueItem q) => switch (q) {
          _OnlineItem(:final result) => handoffItemFor(result.songId,
              subsongIdx: result.subsongIdx,
              resolvedSubsong: result.resolvedSubsong),
          _LocalItem(:final track) => handoffItemFor(track.onlineId,
              subsongIdx: track.subsongIdx, resolvedSubsong: true),
        };
    final from = (_queueIdx - 20)
        .clamp(0, math.max<int>(0, _queue.length - kHandoffMaxItems));
    final items = <HandoffItem>[];
    var cur = -1;
    for (var k = from;
        k < _queue.length && items.length < kHandoffMaxItems;
        k++) {
      final it = itemOf(_queue[k]);
      if (it == null) continue;
      if (k == _queueIdx) cur = items.length;
      items.add(it);
    }
    if (cur < 0) return null;
    final now = _queue[_queueIdx];
    return HandoffSession(
      id: deviceId,
      name: deviceName,
      kind: 'app',
      atMs: DateTime.now().millisecondsSinceEpoch,
      cur: cur,
      posS: _controller.position.floor(),
      title: now.title,
      artist: now.artist ?? '',
      art: _controller.artworkUrl,
      items: items,
    );
  }

  /// Reconstruit ici la file d'un autre appareil, sur sa piste, à sa position.
  Future<bool> _resumeHandoff(HandoffSession s) async {
    final found = await RewampDb.getSongEntries([
      for (var k = 0; k < s.items.length; k++)
        (
          songId: s.items[k].songId,
          subsongIndex: s.items[k].subsong,
          fileName: null,
          // `e`: l'entrée en cours DANS l'élément (un fichier à plusieurs
          // entrées est UN élément de la file du web).
          entryRank: s.items[k].rank ??
              (k == s.cur && s.items[k].subsong == null ? s.entry : null),
        ),
    ]);
    final songs = <SearchResult>[];
    var start = -1;
    for (var k = 0; k < found.length; k++) {
      final r = found[k];
      if (r == null) continue; // retiré du catalogue depuis
      if (k == s.cur) start = songs.length;
      final it = s.items[k];
      // Un élément SANS sous-chanson ni rang désigne le FICHIER: il se déplie
      // ici comme un conteneur, il n'est pas épinglé sur sa première entrée.
      final whole = it.subsong == null && it.rank == null &&
          !(k == s.cur && s.entry != null);
      songs.add(whole ? r.copyWith(resolvedSubsong: false) : r);
    }
    if (songs.isEmpty || !mounted) return false;
    final onIt = start >= 0;
    await _startAlbumQueue(context, songs, startIndex: onIt ? start : 0);
    if (onIt && s.posS > 1) {
      // La piste arrive chargée: le seek est ignoré tant qu'elle s'ouvre.
      for (var i = 0; i < 40 && mounted; i++) {
        if (_controller.hasFile && _controller.duration > 0) break;
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      if (mounted && (_controller.duration <= 0 || s.posS < _controller.duration - 3)) {
        _controller.seek(s.posS.toDouble());
      }
    }
    return true;
  }
  CarPlaySession? _carPlay;
  Future<void> _initCarPlayAndMedia() async {
    await initMediaSession(_controller,
        armAppleCommands: !await CarPlaySession.isConnected());
    if (!Platform.isIOS || !mounted) return;
    _carPlay = CarPlaySession(_controller, CarPlayBrowser(
      library: LocalCarPlayLibrary(),
      queue: () => _controller.queue,
      queueIndex: () => _controller.queueIdx,
      playQueueIndex: (index) => _playAt(index),
      playTracks: (tracks, index) =>
          _startLocalTrackQueue(context, tracks, startIndex: index),
      playPlaylist: (tracks, shuffle) async {
        // Set the mode explicitly: Play preserves playlist order, including
        // when the previous queue had shuffle enabled.
        _shuffleEnabled = shuffle;
        _controller.setShuffleEnabled(shuffle);
        UserSettings.instance.transportShuffle = shuffle;
        await _startLocalTrackQueue(context, tracks);
      },
      playOnline: (song) => _startCarPlayOnlineQueue([song], 0),
      playOnlineQueue: _startCarPlayOnlineQueue,
    ), () => context.l10n);
    await _carPlay!.start();
  }

  Future<void> _startCarPlayOnlineQueue(List<SearchResult> songs, int index) async {
    _exitRadio();
    _queue
      ..clear()
      ..addAll([for (final song in songs) _OnlineItem(song, _seq())]);
    _queueAlbumId = null;
    _queueAlbumName = null;
    _prefetchFailed.clear();
    _prefetchDone.clear();
    _queueIdx = index;
    _syncControllerQueue();
    _refreshQueueNav();
    await _playAt(index);
  }

  void _carPlayPlaybackFailed() {
    if (!(_carPlay?.playback.busy ?? false)) _carPlay?.reportPlaybackError();
  }

  Future<void> _playCarPlayAt(int index) async {
    if (index < 0 || index >= _queue.length) return;
    final item = _queue[index];
    final previous = _lastGoodIdx;
    _queueIdx = index;
    _controller.updateQueueIdx(index);
    _refreshQueueNav(); // Transport skips work before the first byte arrives.
    final cancel = DownloadCancelToken.current!;
    try {
      TrackRecord track;
      if (item is _OnlineItem) {
        final song = await RewampDb.resolveMatchedTrack(item.result);
        cancel.throwIfCancelled();
        // An ALBUM archive (jw_spc, jw_2sf…: a .7z holding one file per
        // track) — what Siri hands over for an album — is never downloaded as
        // one "song": that played an arbitrary member titled "Album (1)".
        // Its server tracklist becomes the queue BEFORE any download, each
        // track resolving its own file when reached, like the phone's album
        // queue; playback starts on the first track.
        if (RewampDb.isArchiveAlbumRow(song)) {
          final tracks = await RewampDb.expandArchiveAlbumRows([song]);
          cancel.throwIfCancelled();
          if (tracks.length > 1 || !identical(tracks.first, song)) {
            _queue.replaceRange(index, index + 1,
                [for (final r in tracks) _OnlineItem(r, _seq())]);
            _syncControllerQueue();
            _refreshQueueNav();
            await _playCarPlayAt(index);
            return;
          }
        }
        track = await _prepareCarPlayOnline(song);
        cancel.throwIfCancelled();
        final rows = _rotateToTopEntry(song, await _subsongEntries(
            song.copyWith(localPath: track.filePath)));
        cancel.throwIfCancelled();
        // Expanded rows naming DIFFERENT files (an album container that is
        // not an archive row): each track is its own file. Rebuilt WITHOUT
        // the downloaded file's localPath — rows carrying it all replayed
        // that one file (downloadAndPlay plays a row's localPath as is).
        if (carPlayRowsSpanFiles(rows)) {
          final fresh = _rotateToTopEntry(song, await _subsongEntries(song));
          cancel.throwIfCancelled();
          _queue.replaceRange(index, index + 1,
              [for (final r in fresh) _OnlineItem(r, _seq())]);
          _syncControllerQueue();
          _refreshQueueNav();
          await _playCarPlayAt(index);
          return;
        }
        // One row: the download already resolved it (file AND subsong — an
        // RSN member's real index comes from the archive, not from the row).
        final expanded =
            rows.length < 2 ? const <TrackRecord>[] : carPlayResolvedSubsongs(track, rows);
        if (expanded.isNotEmpty) {
          track = expanded.first;
          _queue.replaceRange(index, index + 1,
              [for (final t in expanded) _LocalItem(t, _seq())]);
          _syncControllerQueue();
          _refreshQueueNav();
        }
      } else {
        track = (item as _LocalItem).track;
        if (isDeferredArchiveTrack(track)) {
          await _expandDeferredArchive(item);
          cancel.throwIfCancelled();
          if (index < _queue.length) await _playCarPlayAt(index);
          return;
        }
        if (track.filePath.isNotEmpty && !await LocalRoots.instance.existsHere(track.filePath)) {
          await LocalRoots.instance.materialize([track.filePath]);
          cancel.throwIfCancelled();
        }
        if (track.filePath.isNotEmpty && !await LocalRoots.instance.existsHere(track.filePath)) {
          await RewampDb.reExtractForMissingLocalPath(track.filePath);
        }
        cancel.throwIfCancelled();
        if (!await LocalRoots.instance.existsHere(track.filePath)) {
          if (track.onlineId == null) throw StateError('File is unavailable');
          final song = await RewampDb.getSongEntry(track.onlineId!,
              fileName: track.filePath.isEmpty ? null : p.basename(track.filePath));
          cancel.throwIfCancelled();
          if (song == null) throw StateError('Catalogue track unavailable');
          track = await _prepareCarPlayOnline(
              song.withSubsong(track.subsongIdx, title: track.displayTitle));
          cancel.throwIfCancelled();
          _queue[index] = _LocalItem(track, item.seq);
          _syncControllerQueue();
        }
      }
      cancel.throwIfCancelled();
      if (!mounted) throw const DownloadCancelledException();
      await _playResolvedLocal(track);
      cancel.throwIfCancelled();
      if (!_controller.isPlaying) throw StateError('Unable to decode track');
      _afterQueuePlayback();
    } catch (_) {
      // A superseded download must not restore the old highlight or playback.
      if (cancel.isCancelled && (_carPlay?.playback.ownsCurrent ?? false)) {
        _restoreQueueIdx(previous); // Explicit Cancel, with no newer selection.
      }
      cancel.throwIfCancelled();
      _restoreQueueIdx(previous);
      rethrow;
    }
  }

  Future<TrackRecord> _prepareCarPlayOnline(SearchResult song) async {
    TrackRecord? track;
    // Use exactly the phone's resolver: mirrors, cached files, album archives,
    // auxiliary PSF files and subsong identities follow the same code path.
    await downloadAndPlay(context, song, (path, title, {
      artist, album, albumId, formatExt, onlineId, artworkUrl, artworkTargetDir,
      int subsongIdx = 0, durationS, subsongCount,
    }) {
      DownloadCancelToken.current?.throwIfCancelled();
      track = TrackRecord(id: '${onlineId ?? song.songId}?subsong=$subsongIdx',
        filePath: path, entryPath: '', subsongIdx: subsongIdx,
        title: title, artist: artist, metaAlbum: album, albumId: albumId,
        formatExt: formatExt, onlineId: onlineId, artworkUrl: artworkUrl,
        durationS: durationS, subsongCount: subsongCount,
        source: 'online', collectionSlug: song.collection,
        platformName: song.platform, year: song.year,
        isFavorite: false, inLibrary: false, playCount: 0);
    }, showUI: false);
    if (track == null) throw StateError('Download produced no playable track');
    return track!;
  }
  late final List<Widget> _screens;
  Timer? _ticker;
  /// L'onglet affiché. Initialisé au réglage « onglet au lancement » — lu ICI
  /// et pas dans le build: c'est un point de DÉPART, pas un état lié.
  int _index = UserSettings.instance.launchTab.index;

  // ── Unified playback queue ───────────────────────────────────────────────────
  final _queue    = <_QueueItem>[];
  // ── Endless "radio" over a featured series ───────────────────────────────────
  // Non-empty ⇒ radio mode: the queue is a rolling window over this album/
  // playlist pool. On every advance one fresh random-entry track is resolved
  // and appended, and stale entries beyond a small back-window are trimmed —
  // so the station never ends yet stays cheap, and the user can still step back
  // a few tracks (to favourite / add to library / a playlist). Any explicit new
  // play or queue edit exits radio (_exitRadio).
  List<FeaturedSlot> _radioPool = const [];
  bool _radioResolving = false;              // guard: one refill in flight
  final _rand = Random();
  static const int _radioAhead  = 3;         // tracks kept ahead of current
  static const int _radioBehind = 8;         // past tracks kept for back-nav

  // ── Radio d'une LISTE (list_station.dart) ────────────────────────────────
  // Non nul ⇒ la file en cours est une station sur la portée d'un écran
  // (collection, artiste, facettes…). Même FENÊTRE GLISSANTE que la radio de
  // série ci-dessus ([_radioAhead] devant, [_radioBehind] derrière): une radio
  // ne déroule pas 50 morceaux dans la file (retour auteur du 2026-11-01).
  // Les lots du serveur attendent dans [_stationBuffer]. Contrairement à la
  // radio de série, ajouter à la file ne la quitte pas (comme le ∞); seul un
  // NOUVEAU lancement la quitte (_exitStation).
  //
  // Le tampon tient des LIGNES du catalogue (SearchResult) ou des CHEMINS de
  // fichiers locaux (String, radio du navigateur local): _stationItemOf fait
  // l'entrée de file de l'une ou de l'autre.
  Future<List<Object>> Function()? _station;
  final List<Object> _stationBuffer = [];
  bool _stationFilling = false;
  /// La fin de file qui n'a RIEN donné: pas de nouvelle demande à chaque
  /// tick, seulement quand la file a changé ou sur « suivant ».
  String? _stationDrySignature;
  // Consecutive queue-item download failures — 3 in a row = stop auto-skipping
  // (network most likely down) instead of burning through the whole queue.
  int _consecutiveDlFailures = 0;
  // Song ids we've already tried to rescue with a source refresh after an
  // origin-gone (404) failure — so a mirror that ALSO fails can't loop us.
  final Set<String> _sourceRefreshedIds = <String>{};
  // Consecutive native-decode (loadFile) failures — a file that downloaded fine
  // but the decoder refused (corrupt module, or a mis-tagged row asking for a
  // ?subsong=N the file doesn't have). Same 3-in-a-row cap as downloads, so a
  // run of bad rows skips forward once each instead of spamming loadFile FAILED.
  int _consecutiveLoadFailures = 0;
  // Local path of the queue entry currently being PREFETCHED (the next entry
  // that needs a real download), so we don't launch it twice. Cleared when that
  // download finishes. See _prefetchNextDownload.
  String? _prefetchingPath;
  // Prefetch targets whose speculative download already failed this queue — so a
  // broken source (e.g. a whole collection with malformed mirror URLs) isn't
  // re-hammered on every track advance. Cleared when a fresh queue is built.
  final Set<String> _prefetchFailed = {};

  /// Entrées qu'un pré-téléchargement a déjà SERVIES, clefées comme la sonde
  /// qui les a choisies (chemin attendu, ou id de catalogue).
  ///
  /// ⚠️ Ce n'est pas un doublon de `_prefetchFailed`: il ferme le TROISIÈME
  /// cas, celui que l'invariant de terminaison de [_chainPrefetch] ne couvrait
  /// pas. Une entrée était réputée consommée si elle était sur le disque OU en
  /// échec — mais un téléchargement peut RÉUSSIR sans se poser au chemin
  /// sondé: quand la ligne du catalogue nomme l'ARCHIVE
  /// (`…thelastchapter.zip` comme s'il s'agissait du fichier audio), le pick
  /// générique rend le vrai membre (`Traymuss - The Last Chapter.flac`) et le
  /// chemin attendu reste éternellement absent. L'entrée n'était alors NI sur
  /// le disque NI en échec: le chaînage la reprenait sans fin, ré-extrayant
  /// 44 Mo par tour.
  final Set<String> _prefetchDone = {};
  // Bumped when the search tab is re-selected → SearchScreen resets criteria.
  final _searchResetTick = ValueNotifier<int>(0);
  /// ⌘F: focus dans le champ de recherche, même onglet déjà affiché.
  final _searchFocusTick = ValueNotifier<int>(0);
  // `--search` (ligne de commande): (numéro, texte), voir SearchScreen.
  final _searchQueryRequest = ValueNotifier<(int, String)?>(null);
  int   _queueIdx = -1;
  // Index of the last entry that ACTUALLY started playing (loadFile ok). A
  // failed jump restores the counter/highlight to this so the display never
  // strands on an unplayable entry while the audio stays on the real track.
  int   _lastGoodIdx = -1;
  // The single-file multi-subsong container currently playing (subsongIdx 0),
  // or null when the current item isn't such a container. Set at play time
  // (not derived from _queue, which single online plays don't populate) so the
  // player can offer a "subsongs" link. See _currentContainerResult.
  SearchResult? _playingContainer;
  // Monotonic — assigns each _QueueItem its "proper order" slot (see
  // _QueueItem.seq); never reset, only ever increases.
  int _nextQueueSeq = 0;
  int _seq() => _nextQueueSeq++;
  // Restored from the preferences (see UserSettings.transportShuffle): a
  // transport mode survives quitting the app. The saved queue is stored in its
  // SHUFFLED order, so a restore must not re-shuffle — only mirror the flag.
  bool _shuffleEnabled = UserSettings.instance.transportShuffle;

  // ── Sidebar queue panel visibility ────────────────────────────────────────────
  /// A drag is hovering the window (drop feedback).
  bool _dragOver = false;
  bool _showSidebarQueue = false;

  // One Navigator key per tab so each tab has its own navigation stack.
  // Navigation inside a tab (e.g. artist → song list) stays within that
  // tab's area; the sidebar and MiniPlayer are never affected.
  // Un navigateur par onglet — l'index de [ShellTab] EST l'index d'écran.
  final _navKeys =
      List.generate(ShellTab.values.length, (_) => GlobalKey<NavigatorState>());
  /// What each tab currently has stacked, newest last — fed by a real
  /// NavigatorObserver so it also sees the pushes that do NOT go through
  /// [_pushOnTab] (an artist opened from an album screen, say). An untracked
  /// route contributes a null, which simply never matches a name.
  late final _navStacks =
      List.generate(ShellTab.values.length, (_) => <String?>[]);
  late final _navObservers = List.generate(
      ShellTab.values.length, (i) => _TabRouteObserver(_navStacks[i]));

  static const double _desktopBreakpoint = 600.0;

  // ── Full player, hosted as an OVERLAY rather than a route ────────────────
  //
  // A route cannot be pushed while a finger is down: the push cancels the
  // in-flight pointer, so the drag stops being reported and the transition
  // freezes (measured — see MiniPlayer.onDragOpen). Anything drawn INSTEAD of
  // the player during the drag is an imitation that drifts from it. So the
  // player is the real widget, mounted here, and "open" is this controller.
  //
  // Mounted LAZILY and unmounted at 0: keeping it alive would keep a GL
  // visualizer running behind every screen.
  late final AnimationController _playerCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 260),
  )..addStatusListener(_onPlayerAnimStatus);
  bool _playerMounted = false;

  /// A finger currently owns the open animation. While it does, a value of 0
  /// is a POSITION, not a verdict: dragging up, back down past the start and up
  /// again crosses 0 mid-gesture, and unmounting there left the nav bar being
  /// pushed by a player that no longer existed.
  bool _playerDragActive = false;

  void _onPlayerDragBegin() {
    _playerDragActive = true;
    _mountPlayer();
  }

  void _onPlayerDragEnd() {
    _playerDragActive = false;
    // The release may leave it exactly at 0, where no status CHANGE fires and
    // the listener below would never run — an invisible player left mounted,
    // visualizer and all.
    //
    // Unless the release ARMED an opening fling: a flick up from exactly the
    // start (dragged up, back down to 0, flicked) is still at 0 on this frame
    // and would be torn down mid-open.
    if (_playerCtrl.value == 0 &&
        _playerCtrl.status != AnimationStatus.forward) {
      _unmountPlayer();
    }
  }

  void _unmountPlayer() {
    if (!_playerMounted || !mounted) return;
    _openFromRect = null;
    setState(() => _playerMounted = false);
  }

  void _onPlayerAnimStatus(AnimationStatus s) {
    // Back to 0 → unmount, which stops the visualizer. PlayerScreen.dispose
    // clears playerUiCloser itself, so nothing to undo here.
    if (s == AnimationStatus.dismissed && !_playerDragActive) {
      _unmountPlayer();
    }
  }

  /// Whether the back button should close the player rather than leave the app.
  /// Keyed on MOUNTED, not on the animation value: the value moves without a
  /// setState, so a PopScope reading it would never rebuild — and mounted is
  /// true over exactly the window where back must mean "close the player".
  bool get _playerOpen => _playerMounted;

  // The open animation reads in THREE beats, and each needs its own span or
  // the whole thing looks like one box growing:
  //   1. the bar BECOMES the player — full width, corners, cross-fade;
  //   2. it PUSHES the nav bar off the bottom and takes its place;
  //   3. it climbs, top edge under the finger, for the rest of the gesture.
  // Beat 1 has to be seen (4 % was ~30 px of thumb, over before the eye), beat
  // 2 has to follow it rather than run with it, or nothing is being pushed.

  /// Share spent on beat 1. ~12 % of a 1:1 drag ≈ 95 px of thumb travel.
  static const double _kEmergeFraction = 0.12;

  /// Share spent on beat 2, starting where beat 1 ends. It now spans the
  /// WHOLE remainder of the animation: the player pushes the nav bar down
  /// progressively all the way through (bottom edge and bar still travel
  /// together), instead of expelling it in a quick 10 % burst.
  static const double _kPushFraction = 1.0 - _kEmergeFraction;

  /// Where the cross-fade is complete — a touch before beat 1 ends, so the bar
  /// is already fully covered when it stops being carried along. ONE constant:
  /// the overlay's opacity and the bar's follow must end together or the bar
  /// visibly parts company with the player.
  static const double _kFadeEnd = _kEmergeFraction * 0.8;

  /// How far the nav bar has been shoved down, in pixels, at the current point
  /// of the open animation. Zero while the bar is still turning into the
  /// player: it is the player REACHING the bottom that pushes, not its
  /// appearing.
  /// Progress of the push beat (0 → 1 over beat 2). Shared by the downward
  /// push (two-line mode) and the leftward push of the condensed pill.
  double get _navBarPushProgress =>
      ((_playerCtrl.value - _kEmergeFraction) / _kPushFraction)
          .clamp(0.0, 1.0)
          .toDouble();

  double _navBarPush(BuildContext context) {
    final p = _navBarPushProgress;
    if (p <= 0) return 0;
    // Its whole travel plus the gap and the bottom inset, so it is fully gone
    // rather than half-visible at the edge.
    return p *
        (_kNavBarHeight +
            _kGlassGap +
            _kNavBarLift +
            MediaQuery.of(context).padding.bottom);
  }

  /// Marks the mini player so the opening animation can start FROM its rect —
  /// the player grows out of the bar instead of sliding in from the screen
  /// edge (see the overlay's builder).
  final GlobalKey _miniPlayerKey = GlobalKey();

  /// The mini player's rect, CAPTURED ONCE when the player mounts.
  ///
  /// Not re-measured per frame, and that is load-bearing now that the bar is
  /// translated to follow the finger: `localToGlobal` accounts for the
  /// transform, so measuring live would feed the bar's own movement back into
  /// the rect it is derived from.
  Rect? _openFromRect;

  /// Where the mini player sits on screen, or null when it is not laid out
  /// (nothing playing, desktop sidebar, first frame). Null falls the animation
  /// back to a plain bottom-edge slide.
  Rect? _miniPlayerRect() {
    final box = _miniPlayerKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// How far the mini player has been carried UP with the opening player, in
  /// pixels (negative = up). It stays glued to the player's top edge until the
  /// cross-fade is over — past that it is fully covered, so it stops moving
  /// rather than drifting behind an opaque screen.
  double _miniPlayerFollow() {
    final from = _openFromRect;
    if (from == null) return 0;
    final v = _playerCtrl.value.clamp(0.0, _kFadeEnd);
    // The player's top edge rises by exactly this much (see the overlay's
    // builder: top = lerp(from.top, 0, v)), so the two travel together.
    return -from.top * v;
  }

  /// Mounts the player without animating it — the caller then drives
  /// [_playerCtrl] (a finger) or forwards it (a tap).
  void _mountPlayer() {
    if (_playerMounted) return;
    if (_controller.filePath == null) return;
    _playerIntentSeq++;
    // Measured BEFORE the bar starts moving, and kept for the whole animation.
    _openFromRect = _miniPlayerRect();
    setState(() => _playerMounted = true);
  }

  void _closePlayerOverlay() {
    if (!_playerMounted) return;
    _playerIntentSeq++;
    _playerCtrl.reverse();
  }

  /// Bumped every time the player is opened or closed — by a tap on the mini
  /// player, a drag, the close button, the back button, OR by a chip inside
  /// the player navigating away.
  ///
  /// Navigating from the player arms "put the player back when this screen
  /// pops" (see [_pushOnTab]). That promise is only valid as long as nobody
  /// touches the player meanwhile: open the player again from the mini bar
  /// while standing on the album screen, close it, go back — and the stale
  /// promise used to summon the player a second time, so back did not go back.
  /// Comparing this counter makes the promise expire on the first manual
  /// gesture; there is no "player position in the navigation stack" to keep in
  /// sync, because the player is an overlay and has none.
  int _playerIntentSeq = 0;
  // ── Condensed bottom chrome (Apple-Music-style) ──────────────────────────
  //
  // On a phone, once the user starts scrolling vertically while the mini
  // player is visible, the two bottom slabs collapse onto ONE line: the nav
  // bar shrinks to just the selected icon (left-aligned) and the mini player
  // drops level with it, taking the remaining width. Tapping the condensed
  // nav icon restores the two-line layout. Everything is driven by
  // [_chromeCtrl] (0 = two lines, 1 = one line).
  late final AnimationController _chromeCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late final Animation<double> _chromeT =
      CurvedAnimation(parent: _chromeCtrl, curve: Curves.easeInOutCubic);
  bool _chromeCondensed = false;

  /// Profondeur du scrollable dont l'utilisateur tient le drag (null = aucun).
  /// Seules ses notifications décident du chrome — voir le NotificationListener
  /// du corps, et le piège des marquees verticaux qu'il documente.
  int? _chromeDragDepth;

  void _setChromeCondensed(bool v) {
    // Without a mini player there is nothing to pair the pill with — the nav
    // bar alone stays full-width.
    if (v && !_controller.hasFile) return;
    if (_chromeCondensed == v) return;
    _chromeCondensed = v;
    if (v) {
      _chromeCtrl.forward();
    } else {
      _chromeCtrl.reverse();
    }
  }

  /// Hauteur réservée au mini-lecteur flottant (expérimentation verre).
  static const double _kMiniPlayerHeight = 52.0;
  /// Hauteur de la barre de navigation. Material 3 la met à 80 par défaut, ce
  /// qui est haut pour une dalle flottante; la valeur est imposée à la
  /// NavigationBar ET sert au calcul des décalages — les deux DOIVENT rester
  /// égales, sinon le mini-lecteur flotte trop haut ou passe sous la barre.
  static const double _kNavBarHeight = 52.0;
  /// Le strict minimum pour que le mini-lecteur se lise comme une dalle
  /// posée AU-DESSUS de la barre, et non collée à elle.
  static const double _kGlassGap = 6.0;
  /// Marge latérale des deux dalles: elles ne doivent pas toucher les bords de
  /// la fenêtre, sinon elles se lisent comme des barres pleine largeur et non
  /// comme des dalles posées par-dessus le contenu.
  static const double _kGlassInset = 10.0;
  /// Même raison en bas: la barre de navigation est décollée du bord, ce qui
  /// permet aussi d'arrondir ses quatre coins.
  static const double _kNavBarLift = 6.0;
  // Nav rail shows labels when there is enough horizontal room.
  static const double _kExtendedNavRailBreakpoint = 800.0;

  @override
  void initState() {
    super.initState();
    // Home rails only refetch when HomeRefresh says so — the home subtree lives
    // in the IndexedStack below and is never rebuilt from scratch.
    WidgetsBinding.instance.addObserver(this);
    // Queue fallbacks for screens that reach the options sheet without the
    // callbacks threaded through (facet browser, party/playlist details, …).
    globalOnQueueAdd      = _onQueueAdd;
    globalOnAlbumQueueAdd = _onAlbumQueueAdd;
    globalOnPlayAlbum     = _startAlbumQueue;
    // "Lire maintenant": replaces the queue. Uses OUR context, never the
    // caller's — the options sheet pops itself before invoking, and
    // _startAlbumQueue bails on an unmounted ctx.
    globalOnPlayNowSong   = (r) => _startAlbumQueue(context, [r]);
    // Blind test (quiz_playback.dart): le lecteur se met de côté pendant une
    // partie — arrêté et replié, rien de ce qu'il publie ne doit nommer
    // l'extrait —, puis réaffiche la piste courante de la file, à l'arrêt.
    quizOpenHook = () { if (mounted) _onTabSelected(ShellTab.quiz.index); };
    quizEnterHook = () {
      _controller.clearNextTrack();
      _controller.stopAndTearDown();
    };
    // ⚠️ Différé: la sortie arrive aussi du `dispose` de l'écran de partie,
    // où notifier le contrôleur lèverait (arbre verrouillé).
    quizExitHook = () => Future<void>(() {
          if (!mounted || _controller.hasFile) return;
          if (_queueIdx >= 0 && _queueIdx < _queue.length) {
            unawaited(_primeQueueEntry(_queue[_queueIdx]));
          }
        });
    globalOnPlayNowAlbum  = (songs) => _startAlbumQueue(context, songs);
    globalOnLocalQueueAdd = _onLocalQueueAdd;
    globalQueueHasContent = () => _queue.isNotEmpty || _controller.hasFile;
    globalOnStartFeaturedRadio = _startFeaturedRadio;
    globalOnStartStation  = _startStation;
    globalStartItemsStation = _startItemsStation;
    globalOnNavigateTag   = _pushTagSearch;
    globalOnOpenProduction = _pushProduction;
    globalOnOpenGroup     = _pushGroup;
    // « Voir l'album » / « Voir les subsongs » depuis N'IMPORTE QUELLE liste:
    // le lecteur les offrait déjà, les listes non — un tap n'y menait qu'à la
    // lecture. La feuille de choix décide seule, ces deux crochets lui donnent
    // de quoi naviguer.
    globalOnNavigateAlbum = _pushAlbumScreen;
    globalOnNavigateArtist = _pushArtistScreen;
    globalOnOpenSubsongs  = _openSubsongList;
    globalOnOpenSubsongsForTrack = _openSubsongListForTrack;
    globalOnOpenPresets   = _pushPresets;
    globalOpenLocalPaths  = _openLocalPaths;
    globalOpenLocalRadio  = _startLocalStation;
    globalOpenLocalArchiveAt = _openLocalArchiveAt;
    globalOpenExternalPaths = _openExternalPaths;
    globalRunCliCommand   = _runCliCommand;
    // Raccourcis clavier du bureau: UN répartiteur global (app_shortcuts.dart).
    AppShortcuts.install(_ShellShortcutActions(this));
    TvFocus.railSelectedIndex = () => _index;
    RewampDb.ambientCancelTick.addListener(_onAmbientCancel);
    // Dock drop / Open With / double-click. Set the hook FIRST:
    // the native buffer is drained immediately and its contents
    // are cleared on the native side by that very call.
    listenForOpenedFiles();
    // « Au démarrage: mini lecteur » (sans --mini ni --window sur la ligne):
    // le natif garde la fenêtre invisible jusqu'à ce que ce soit fait.
    if (launchPlan.miniFromSetting) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_enterMiniAndReveal());
      });
    }
    // Play path for the competition screen's entries (podium badges land there).
    globalOnPlayOnlineSong = _downloadAndPlayOnline;
    // Welcome carousel (welcome page + a short tour), once per install. After the
    // first frame so it lands on top of the shell rather than racing it, and
    // after the launch intro has had its moment.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      // Shown even when the app was launched BY a file: gating it on "the next
      // ordinary launch" means someone who only ever double-clicks modules
      // never gets one. It does not block playback — the track is already
      // playing behind it.
      if (mounted) await Onboarding.maybeShow(context);
    });
    final audio = RewampAudio();
    final ok = audio.init();
    if (!ok) debugPrint('rewamp_audio: init failed');
    // [crossfade] du producteur: builds DEBUG seulement.
    audio.setDiagLogs(kDebugMode);
    // The buffer we ASKED for is only a request; on iOS audio_service owns the
    // AVAudioSession and reconfigures it right after this. Print what the device
    // actually negotiated — every "we have N ms of slack" conclusion rests on it.
    if (!kReleaseMode && ok) {
      final ms = audio.devicePeriodMs;
      debugPrint('rewamp_audio: device buffer = '
          '${ms.toStringAsFixed(1)}ms × ${audio.devicePeriods} periods '
          '= ${(ms * audio.devicePeriods).toStringAsFixed(0)}ms de marge '
          '(demandé: ${audio.deviceRequestedPeriodMs}ms)');
    }

    _controller = PlayerController(audio);
    // Le parcours des dossiers liés cède tant qu'un morceau se charge.
    LocalRoots.userBusy = () => _controller.loadInFlight;
    // Android: un compagnon que le moteur n'a pas trouvé dans le cache de
    // mise en scène est copié depuis le dossier lié, puis le morceau rechargé.
    if (Platform.isAndroid) {
      PlayerController.onMissedCompanions = LocalRoots.instance.stageMissed;
      // … sauf si le moteur lit le dossier EN PLACE (local_roots.dart).
      LocalRoots.vfsAvailable = () => RewampAudio().vfsAvailable;
      LocalRoots.vfsSetRoot = RewampAudio().setVfsRoot;
    }
    // « En direct »: présence de cette instance + comptes pour la pastille de
    // l'accueil (live_service.dart). Juste après la naissance du contrôleur:
    // plus haut dans initState il n'existe pas encore (LateInitializationError).
    LiveService.instance.start(_controller);
    // « Reprendre sur cet appareil » (session_handoff.dart): la file qui JOUE
    // est publiée sur le compte, celle d'un autre appareil est proposée.
    SessionHandoff.instance
      ..snapshot = _handoffSnapshot
      ..resumer = _resumeHandoff;
    _controller.stateChanges.addListener(_onHandoffState);
    _handoffBeat = Timer.periodic(const Duration(seconds: 60), (_) {
      if (_controller.isPlaying) SessionHandoff.instance.publish();
    });
    unawaited(Future<void>.delayed(const Duration(seconds: 3),
        () => SessionHandoff.instance.check(force: true)));
    _controller.queueTrackIdsResolver = _queueTrackIds;
    _controller.onToggleShuffle = _toggleShuffle;
    // The shuffle flag is restored from the preferences; the controller only
    // MIRRORS it for the queue panel, so hand it over at birth (loopMode reads
    // the pref itself — it is the controller's own state).
    _controller.setShuffleEnabled(_shuffleEnabled);
    _applyPlaybackLibraryPrefs(audio);
    UserSettings.instance.addListener(_onSettingsChanged);
    _controller.onTrackEnded = () {
      final mode = _controller.loopMode;
      if (mode == 2) {
        // Filet, plus le mécanisme: repeat-morceau est une boucle forcée
        // INFINIE (effectiveForceLoopMode), donc le moteur ne rend normalement
        // jamais la main ici — un format à point de boucle reboucle sa région
        // au lieu de repartir de l'intro. On n'arrive dans cette branche que
        // si le mode a été armé EN COURS de morceau (l'instantané moteur date
        // de l'ouverture): le rechargement ci-dessous reprend le bon.
        _controller.replayCurrent();
      } else if (mode == 1 && !_controller.canGoNext && _queue.isNotEmpty) {
        // Loop the queue: wrap to the first item once the last one ends.
        _reshuffleForNewPass();
        _playAt(0);
      } else if (_controller.canGoNext) {
        // Ce que la conclusion « la piste est finie » DÉCLENCHE: l'avance de
        // file. La ligne dit d'où on part, pour que le journal se lise de bout
        // en bout (source de la commande → fin de piste → avance).
        logTransport('avance file', source: 'fin de piste',
            detail: 'idx=$_queueIdx/${_queue.length}');
        _controller.goNext();
      } else if (_queue.isNotEmpty) {
        // Nothing advanced: the queue is done. Arm the restart so the next play
        // press opens the FIRST entry instead of replaying the last one (the
        // decoder still holds it, which is the only reason it replayed).
        _controller.queueExhausted = true;
      }
    };
    // Gapless: the ear crossed a staged boundary → adopt without reloading;
    // and the staged snapshot depends on the transport loop mode.
    _controller.onTrackHandoff = _onTrackHandoff;
    // ⚠️ `_refreshQueueNav` en plus de l'armement: sur la DERNIÈRE piste, c'est
    // le mode qui décide si « suivant » existe (il reboucle vers la première).
    // Sans ça, armer repeat n'allumait le bouton qu'au changement de piste
    // suivant — c'est-à-dire jamais, puisqu'il n'y en a pas.
    _controller.onLoopModeChanged = () {
      _refreshQueueNav();
      unawaited(_armNext());
    };
    _controller.onRestartQueue = () {
      if (_queue.isEmpty) return;
      _reshuffleForNewPass();
      _playAt(0);
    };
    _controller.onGoToQueueIndex = (i) {
      if (i >= 0 && i < _queue.length) _playAt(i);
    };
    _controller.onReorderQueue = _reorderQueue;
    _controller.onRemoveFromQueue = _removeFromQueue;
    _controller.onClearQueue = _clearQueue;
    _controller.onToggleAutoplay = _toggleAutoplay;
    _controller.onLoadResult = _onLoadResult;
    _controller.onTrackDeleted = _onTrackDeleted;
    _wireSleepTimer();
    // First play press on a restored (primed) queue actually loads the track.
    _controller.onResumePrimed = () => _playAt(_queueIdx);

    _ticker = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) {
        // Chronométré pour les stats d'images (REWAMP_VIZ_STATS=1): un tick
        // qui coûte 50 ms quatre fois par seconde EST une saccade régulière.
        final sw = FrameStats.enabled ? (Stopwatch()..start()) : null;
        _controller.tick();
        _logUnderruns();
        if (sw != null) FrameStats.instance.noteTick(sw.elapsedMicroseconds / 1000.0);
      },
    );

    // System media session (lock screen / Control Center / artwork / remote).
    // Playback stays in the C engine; this only mirrors state + forwards
    // commands. No-op on Windows/Linux. Fire-and-forget.
    unawaited(_initCarPlayAndMedia());

    // Restore recently-played list from the local DB.
    _controller.loadHistory();

    // Restore the playback queue from the previous session (paused on the
    // track that was playing). No-op after a crash during a track load.
    _restoreQueueAtLaunch();

    // Register anonymous user on first launch (no-op if UUID already stored).
    _ensureUserId();

    _screens = [
      _TabNavigator(
        navKey: _navKeys[0],
        observer: _navObservers[0],
        child: HomeScreen(
          controller: _controller,
          onFileReady: _onFileReady,
          onPlayAlbum: _startAlbumQueue,
          onPlayLocalAlbum: _startLocalTrackQueue,
          onLocalTracksQueueAdd: _onLocalTracksQueueAdd,
          onPlaySingleLocalFile: _onSingleLocalFileReady,
        ),
      ),
      _TabNavigator(
        navKey: _navKeys[1],
        observer: _navObservers[1],
        child: SearchScreen(
          onFileReady:     _onSingleLocalFileReady,
          onPlayAlbum:     _startAlbumQueue,
          onQueueAdd:      _onQueueAdd,
          onAlbumQueueAdd: _onAlbumQueueAdd,
          resetTick:       _searchResetTick,
          focusTick:       _searchFocusTick,
          queryRequest:    _searchQueryRequest,
        ),
      ),
      // Onglet « Local » — ce que CET APPAREIL possède: deux arbres
      // (téléchargements, imports) et les gestes qui font entrer des fichiers.
      _TabNavigator(
        navKey: _navKeys[2],
        observer: _navObservers[2],
        child: LocalTabScreen(
          onPlayFiles:  _pickAndPlayLocalFiles,
          onPlayFolder: _pickAndPlayLocalFolder,
        ),
      ),
      _TabNavigator(
        navKey: _navKeys[3],
        observer: _navObservers[3],
        child: LibraryScreen(
          onPlayTrack:       _onSingleLocalFileReady,
          onDownloadTrack:   _downloadLibraryTrack,
          onPlayOnline:      (c, r) => _downloadAndPlayOnline(c, r),
          onPlayAlbum:       _startAlbumQueue,
          onPlayLocalAlbum:  _startLocalTrackQueue,
          onNavigateAlbum:   (name, {collection, platform, artworkUrl, albumId}) =>
              _navKeys[ShellTab.library.index].currentState?.push(MaterialPageRoute(
                builder: (_) => AlbumDetailScreen(
                  albumName:       name,
                  albumId:         albumId,
                  collectionSlug:  collection,
                  platformName:    platform,
                  artworkUrl:      artworkUrl,
                  onTap:           (c, r) => _downloadAndPlayOnline(c, r),
                  onPlayAlbum:     _startAlbumQueue,
                  onPlayLocalAlbum: _startLocalTrackQueue,
                  onQueueAdd:      _onQueueAdd,
                  onAlbumQueueAdd: _onAlbumQueueAdd,
                ),
              )),
          onNavigateArtist:  (name, {collection, artistId}) =>
              _navKeys[ShellTab.library.index].currentState?.push(MaterialPageRoute(
                builder: (_) => ArtistResultsScreen(
                  artistName:      name,
                  artistId:        artistId,
                  collection:      collection,
                  onTap:           (c, r) => _downloadAndPlayOnline(c, r),
                  onPlayAlbum:     _startAlbumQueue,
                  onQueueAdd:      _onQueueAdd,
                  onAlbumQueueAdd: _onAlbumQueueAdd,
                  onNavigateTag:   _pushTagSearch,
                ),
              )),
        ),
      ),
      _TabNavigator(
        navKey: _navKeys[4],
        observer: _navObservers[4],
        child: StatsScreen(onPlayLocalAlbum: _startLocalTrackQueue),
      ),
      _TabNavigator(
        navKey: _navKeys[ShellTab.quiz.index],
        observer: _navObservers[ShellTab.quiz.index],
        child: QuizScreen(controller: _controller),
      ),
      _TabNavigator(
        navKey: _navKeys[ShellTab.settings.index],
        observer: _navObservers[ShellTab.settings.index],
        child: SettingsScreen(
          onHistoryCleared:       () => _controller.loadHistory(),
          onDatabaseReset:        _onDatabaseReset,
          onOnlineLibraryDeleting: _onOnlineLibraryDeleting,
        ),
      ),
      _TabNavigator(
        navKey: _navKeys[ShellTab.help.index],
        observer: _navObservers[ShellTab.help.index],
        child: const HelpScreen(),
      ),
      _TabNavigator(
        navKey: _navKeys[ShellTab.about.index],
        observer: _navObservers[ShellTab.about.index],
        child: const AboutScreen(),
      ),
    ];
  }

  /// Un réglage a changé. Deux effets, et le second est neuf: la barre de
  /// navigation LIT l'ordre des onglets à chaque build, donc revenir de son
  /// éditeur doit reconstruire la coquille — sans ça, ranger ses onglets ne se
  /// voyait qu'au relancement.
  void _onSettingsChanged() {
    _applyPlaybackLibraryPrefs(_controller.audio);
    _onAutoplaySettingChanged();
    if (mounted) setState(() {});
  }

  // Audio-underrun telemetry (debug only). The counter is bumped by the audio
  // callback when the decode-ahead ring came up short — i.e. the decoder failed
  // to stay ahead of playback. Logged from here, NEVER from the audio thread: a
  // print on that thread would itself stall it and cause the very glitch we are
  // chasing. Silent while it stays flat.
  int _lastUnderruns = 0;
  int _lastSlow      = 0;
  int _lastDevLate   = 0;

  void _logUnderruns() {
    // Not kDebugMode: a starved realtime thread is exactly what debug fakes
    // (JIT Dart, unoptimized native). The run that matters is --profile.
    if (kReleaseMode) return;
    final a       = _controller.audio;
    final n       = a.underrunCount;
    final slow    = a.slowReadCount;
    final devLate = a.deviceLateCount;
    if (n == _lastUnderruns && slow == _lastSlow && devLate == _lastDevLate) {
      return;
    }

    // Three causes, three opposite fixes — so name which one just happened.
    // DEVICE-LATE is the real scheduling metric: the old LATE-READ timed how
    // often the DATA SOURCE was read, which stops while paused, so it reported a
    // 720 ms pause as a 720 ms stall.
    final what = <String>[
      if (n > _lastUnderruns)
        'UNDERRUN ×${n - _lastUnderruns} (decoder behind → raise the lead)',
      if (slow > _lastSlow)
        'SLOW-READ ×${slow - _lastSlow} (callback blocked on a lock → our sync)',
      if (devLate > _lastDevLate)
        'DEVICE-LATE ×${devLate - _lastDevLate} (OS did not schedule the '
            'realtime thread)',
    ].join('  |  ');
    final ms = a.underrunFrames * 1000 ~/ 44100;
    debugPrint('rewamp_audio: $what   [underrun=$n (~${ms}ms) slow=$slow '
        'device-late=$devLate  worst device gap='
        '${a.deviceMaxGapMs.toStringAsFixed(0)}ms  worst busy='
        '${a.deviceMaxBusyMs.toStringAsFixed(1)}ms]');

    _lastUnderruns = n;
    _lastSlow      = slow;
    _lastDevLate   = devLate;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // L'app quitte le premier plan (elle peut être tuée sans autre signal):
    // l'écriture groupée de la file part tout de suite.
    if (state != AppLifecycleState.resumed && _persistQueueTimer != null) {
      _persistQueueNow();
    }
    // Back from the background: the featured rail is calendar-driven (a party
    // podium, a "this month N years ago") and the trends move server-side, so
    // stale data is refetched. TTL-guarded inside HomeRefresh.
    if (state == AppLifecycleState.resumed) {
      HomeRefresh.instance.refresh();
      SessionHandoff.instance.check();
      // Also the moment the network is most likely back (another app used it,
      // the device left a tunnel): drain whatever the queue still holds.
      SyncService.instance.kick();
      SyncService.instance.startPolling();
      // projectM preload worker back up (restarted by the next render tick).
      _controller.audio.projectmSetActive(true);
      // iOS: des fichiers ont pu être déposés dans Fichiers › Rewamp.
      LocalRoots.instance.onResumed();
      // Le serveur est-il revenu pendant qu'on était ailleurs? (Sonde légère,
      // sans effet quand tout va bien — network_status.dart.)
      NetworkStatus.instance.probeNow();
      // Mode veille: une suspension a pu dépasser l'échéance (les minuteurs
      // Dart ne tournent pas pendant qu'iOS gèle l'app).
      SleepTimer.instance.check();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      // Deliberately NOT on `inactive`: macOS reports that on every focus loss,
      // and a desktop app sitting visible next to a phone is exactly the case
      // the heartbeat exists for.
      SyncService.instance.stopPolling();
      // Stop the projectM preload worker: a plain pthread, it kept compiling
      // and warm-drawing while backgrounded — forbidden GPU work on iOS that
      // poisoned the pipeline (post-resume preset switches hitched until a
      // full restart).
      _controller.audio.projectmSetActive(false);
      // Ship the accumulated preset-usage batch while the network is still up.
      unawaited(PresetManager.instance.flushUsage());
    }
  }

  @override
  void dispose() {
    // Une écriture de la file en attente part maintenant.
    if (_persistQueueTimer != null) _persistQueueNow();
    _handoffBeat?.cancel();
    _controller.stateChanges.removeListener(_onHandoffState);
    AppShortcuts.uninstall();
    RewampDb.ambientCancelTick.removeListener(_onAmbientCancel);
    _unwireSleepTimer();
    _carPlay?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    SyncService.instance.stopPolling();
    _playerCtrl.dispose();
    _chromeCtrl.dispose();
    _ticker?.cancel();
    _controller.audio.uninit();
    _controller.dispose();
    super.dispose();
  }

  void _applyPlaybackLibraryPrefs(RewampAudio audio) {
    final s = UserSettings.instance;
    // Fondu croisé (0 = gapless pur). Le natif coupe de lui-même les fondus
    // par défaut des moteurs quand c'est actif — transparent.
    audio.setCrossfadeSeconds(s.crossfadeSeconds);
    // Vitesse de lecture (feuille des voix). Le natif l'applique au pas
    // suivant du producteur, et aux pistes suivantes.
    audio.setPlaybackSpeed(s.playbackSpeed);
    // Plafond de cadence des visualiseurs (0 = celle de l'écran). Poussé ICI
    // et pas dans chaque widget: la règle est unique et vit dans le natif, qui
    // la sert aux DEUX chemins de rendu (ticker Dart, boucle SurfaceView).
    audio.vizSetMaxFps(s.vizMaxFps);
    // NSF / NSFe: apply user preference (default: nsfplay).
    for (final ext in ['nsf', 'nsfe']) {
      audio.setPreferredPlugin(ext, s.nsfPlugin);
    }
    // GBS: apply user preference (default: gbsplay).
    audio.setPreferredPlugin('gbs', s.gbsPlugin);
    // .sndh: psgplay by default (whole-machine emulation incl. the STE
    // LMC1992 mixer, native stereo), AtariAudio on request. Both are
    // registered and psgplay probes LOWER, so this call is what actually
    // selects it — without it the registry would fall back to AtariAudio.
    audio.setPreferredPlugin('sndh', s.sndhPlugin == 'psgplay' ? 'psgplay' : 'sndh');
    // .ym: AtariAudio by default (it outscores zxtune; pinned all the same,
    // so the setting is what decides), zxtune on request.
    audio.setPreferredPlugin('ym', s.ymPlugin == 'zxtune' ? 'zxtune' : 'atariaudio_ym');
    // .mid: FluidLite (SoundFont) and mt32emu (Roland MT-32) both score 100;
    // 'auto' pins nothing (FluidLite wins the tie, the MT-32 wins on files
    // carrying its sysex), the other two pin. See preferredMidiPluginFor.
    for (final ext in ['mid', 'midi', 'kar', 'rmi']) {
      audio.setPreferredPlugin(ext, preferredMidiPluginFor(s.midiSynth));
    }
    // XMI / DMX MUS / HMI / HMP / GMF: libADLMIDI by score, libOPNMIDI by pin.
    for (final ext in kDosMidiExts) {
      audio.setPreferredPlugin(ext, s.dosMidiPlugin == 'opnmidi' ? 'opnmidi' : null);
    }
    audio.setEngineParam('mt32', 'model',  s.mt32Model.toDouble());
    audio.setEngineParam('mt32', 'reverb', s.mt32Reverb ? 1 : 0);
    audio.setEngineParam('mt32', 'gain',   s.mt32Gain);
    audio.setEngineParam('adlmidi', 'bank',         s.adlBank.toDouble());
    audio.setEngineParam('adlmidi', 'emulator',     s.adlEmulator.toDouble());
    audio.setEngineParam('adlmidi', 'chips',        s.adlChips.toDouble());
    audio.setEngineParam('adlmidi', 'volume_model', s.adlVolumeModel.toDouble());
    audio.setEngineParam('adlmidi', 'soft_pan',     s.adlSoftPan ? 1 : 0);
    audio.setEngineParam('adlmidi', 'gain',         s.adlGain);
    // Banque IMPORTÉE (null = l'embarquée ci-dessus), par CHEMIN recalculé
    // ici: le réglage ne garde que le nom du fichier.
    audio.setAdlmidiBankFile(
        FmBankManager.instance.selectedPath(FmBankKind.wopl) ?? '');
    audio.setOpnmidiBankFile(
        FmBankManager.instance.selectedPath(FmBankKind.wopn) ?? '');
    audio.setEngineParam('opnmidi', 'bank',         s.opnBank.toDouble());
    audio.setEngineParam('opnmidi', 'emulator',     s.opnEmulator.toDouble());
    audio.setEngineParam('opnmidi', 'chips',        s.opnChips.toDouble());
    audio.setEngineParam('opnmidi', 'volume_model', s.opnVolumeModel.toDouble());
    audio.setEngineParam('opnmidi', 'soft_pan',     s.opnSoftPan ? 1 : 0);
    audio.setEngineParam('opnmidi', 'gain',         s.opnGain);

    // Per-engine parameters (Settings → Moteurs) — read by the plugin's
    // open(), i.e. applied on the next track (re)load.
    audio.setEngineParam('openmpt', 'interpolation', s.omptInterpolation.toDouble());
    audio.setEngineParam('openmpt', 'stereo_sep',    s.omptStereoSep.toDouble());
    audio.setEngineParam('openmpt', 'master_volume', s.omptMasterVolume);
    audio.setEngineParam('openmpt', 'amiga_filter',  s.omptAmigaFilter.toDouble());
    audio.setEngineParam('xmp', 'interpolation',  s.xmpInterpolation.toDouble());
    audio.setEngineParam('xmp', 'stereo_sep',     s.xmpStereoSep.toDouble());
    audio.setEngineParam('xmp', 'amplify',        s.xmpAmplify.toDouble());
    audio.setEngineParam('xmp', 'master_volume',  s.xmpMasterVolume.toDouble());
    audio.setEngineParam('xmp', 'dsp_lowpass',    s.xmpDspLowpass ? 1 : 0);
    audio.setEngineParam('xmp', 'amiga_mixer',    s.xmpAmigaMixer ? 1 : 0);
    audio.setEngineParam('midi', 'mt32_to_gm',    s.midiMt32ToGm ? 1 : 0);
    audio.setEngineParam('gme', 'silence_detection', s.gmeSilenceDetection ? 1 : 0);
    audio.setEngineParam('gme', 'stereo_depth',      s.gmeStereoDepth);
    audio.setEngineParam('gme', 'eq_enabled',        s.gmeEqEnabled ? 1 : 0);
    audio.setEngineParam('gme', 'eq_bass',           s.gmeEqBass);
    audio.setEngineParam('gme', 'eq_treble',         s.gmeEqTreble);
    audio.setEngineParam('gme', 'fade_secs',         s.gmeFadeSeconds.toDouble());
    audio.setEngineParam('nez', 'fade_secs',         s.nezFadeSeconds.toDouble());
    audio.setEngineParam('gbsplay', 'hp_filter',     s.gbsHpFilter.toDouble());
    audio.setEngineParam('psgplay', 'mix',           s.psgMix.toDouble());
    audio.setEngineParam('psgplay', 'pan_a',         s.psgPanA);
    audio.setEngineParam('psgplay', 'pan_b',         s.psgPanB);
    audio.setEngineParam('psgplay', 'pan_c',         s.psgPanC);
    audio.setEngineParam('gsf', 'interpolation',     s.gsfInterpolation ? 1 : 0);
    audio.setEngineParam('gsf', 'lowpass',           s.gsfLowpass ? 1 : 0);
    audio.setEngineParam('gsf', 'echo',              s.gsfEcho ? 1 : 0);
    audio.setEngineParam('uade', 'postfx',           s.uadePostfx ? 1 : 0);
    audio.setEngineParam('uade', 'pan_enabled',      s.uadePanEnabled ? 1 : 0);
    audio.setEngineParam('uade', 'pan_value',        s.uadePanValue);
    audio.setEngineParam('uade', 'headphones',       s.uadeHeadphones ? 1 : 0);
    audio.setEngineParam('uade', 'gain_enabled',     s.uadeGainEnabled ? 1 : 0);
    audio.setEngineParam('uade', 'gain_value',       s.uadeGainValue);
    audio.setEngineParam('uade', 'led',              s.uadeLed.toDouble());
    audio.setEngineParam('uade', 'filter_type',      s.uadeFilterType.toDouble());
    // Pas un moteur: lu par rewamp_open_track pour tout rip CD (voir
    // UserSettings.cdRipDeclick).
    audio.setEngineParam('rewamp', 'cd_rip_declick', s.cdRipDeclick ? 1 : 0);

    audio.setEngineParam('sid', 'engine',          s.sidEngine.toDouble());
    audio.setEngineParam('sid', 'auto_filter',     s.sidAutoFilter ? 1 : 0);
    audio.setEngineParam('sid', 'filter',          s.sidFilter ? 1 : 0);
    audio.setEngineParam('sid', 'second_sid_addr',
        s.sidSecondOn ? s.sidSecondAddr.toDouble() : 0);
    audio.setEngineParam('sid', 'third_sid_addr',
        s.sidThirdOn ? s.sidThirdAddr.toDouble() : 0);
    audio.setEngineParam('sid', 'sampling',        s.sidSampling.toDouble());
    audio.setEngineParam('sid', 'clock',           s.sidClock.toDouble());
    audio.setEngineParam('sid', 'model',           s.sidModel.toDouble());
    audio.setEngineParam('sid', 'f6581_curve',     s.sid6581Curve);
    audio.setEngineParam('sid', 'f6581_range',     s.sid6581Range);
    audio.setEngineParam('sid', 'f8580_curve',     s.sid8580Curve);
    audio.setEngineParam('nsfplay', 'quality',     s.nsfQuality.toDouble());
    audio.setEngineParam('nsfplay', 'lpf',         s.nsfLpf.toDouble());
    audio.setEngineParam('nsfplay', 'hpf',         s.nsfHpf.toDouble());
    audio.setEngineParam('nsfplay', 'region',      s.nsfRegion.toDouble());
    audio.setEngineParam('nsfplay', 'fade_secs',   s.nsfFadeSeconds.toDouble());
    audio.setEngineParam('nsfplay', 'irq',         s.nsfIrq ? 1 : 0);
    // Per-chip emulation options. The C keys are positional (apu1_<i> etc.,
    // matching the nes_* OPT_ enums) — see nsfplay_apply_engine_params.
    audio.setEngineParam('nsfplay', 'apu1_0', s.nsfApu1Unmute ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu1_1', s.nsfApu1PhaseRefresh ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu1_2', s.nsfApu1NonlinearMixer ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu1_3', s.nsfApu1DutySwap ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu1_4', s.nsfApu1NegateSweep ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu2_0', s.nsfApu2Enable4011 ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu2_1', s.nsfApu2PeriodicNoise ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu2_2', s.nsfApu2Unmute ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu2_3', s.nsfApu2DpcmAntiClick ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu2_4', s.nsfApu2NonlinearMixer ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu2_5', s.nsfApu2RandomizeNoise ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu2_6', s.nsfApu2TriangleMute ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu2_7', s.nsfApu2RandomizeTri ? 1 : 0);
    audio.setEngineParam('nsfplay', 'apu2_8', s.nsfApu2DpcmReverse ? 1 : 0);
    audio.setEngineParam('nsfplay', 'n163_0', s.nsfN163Serial ? 1 : 0);
    audio.setEngineParam('nsfplay', 'n163_1', s.nsfN163PhaseReadOnly ? 1 : 0);
    audio.setEngineParam('nsfplay', 'n163_2', s.nsfN163LimitWavelength ? 1 : 0);
    audio.setEngineParam('nsfplay', 'fds_lpf_hz', s.nsfFdsCutoff.toDouble());
    audio.setEngineParam('nsfplay', 'fds_1', s.nsfFds4085Reset ? 1 : 0);
    audio.setEngineParam('nsfplay', 'fds_2', s.nsfFdsWriteProtect ? 1 : 0);
    audio.setEngineParam('nsfplay', 'mmc5_0', s.nsfMmc5NonlinearMixer ? 1 : 0);
    audio.setEngineParam('nsfplay', 'mmc5_1', s.nsfMmc5PhaseRefresh ? 1 : 0);
    audio.setEngineParam('nsfplay', 'vrc7_patch', s.nsfVrc7Patch.toDouble());
    audio.setEngineParam('nsfplay', 'vrc7_opll', s.nsfVrc7Opll ? 1 : 0);
    audio.setEngineParam('highlyexp', 'spu_main',  s.heSpuMain ? 1 : 0);
    audio.setEngineParam('highlyexp', 'spu_reverb', s.heSpuReverb ? 1 : 0);
    audio.setEngineParam('adplug', 'surround',     s.adplugSurround ? 1 : 0);
    audio.setEngineParam(
        'vgm', 'japanese_tags', s.vgmJapaneseTags ? 1 : 0);
    audio.setEngineParam(
        'vgm', 'loop_fade_secs', s.vgmLoopFadeSeconds.toDouble());
    audio.setEngineParam('vgm', 'ym2612_core',     s.vgmYm2612Core.toDouble());
    audio.setEngineParam('vgm', 'ymf262_core',     s.vgmYmf262Core.toDouble());
    audio.setEngineParam('vgm', 'ym3812_core',     s.vgmYm3812Core.toDouble());
    audio.setEngineParam('vgm', 'qsound_core',     s.vgmQsoundCore.toDouble());
    audio.setEngineParam('vgm', 'rf5c68_core',     s.vgmRf5c68Core.toDouble());
    audio.setEngineParam('vgm', 'gb_core',         s.vgmGbCore.toDouble());
    audio.setEngineParam('vgm', 'ym2413_core',     s.vgmYm2413Core.toDouble());
    audio.setEngineParam('vgm', 'ym2151_core',     s.vgmYm2151Core.toDouble());
    audio.setEngineParam('vgm', 'ay8910_core',     s.vgmAy8910Core.toDouble());
    audio.setEngineParam('vgm', 'nes_core',        s.vgmNesCore.toDouble());
    audio.setEngineParam('vgm', 'sn76496_core',    s.vgmSn76496Core.toDouble());
    audio.setEngineParam('vgm', 'saa1099_core',    s.vgmSaa1099Core.toDouble());
    audio.setEngineParam('vgm', 'c6280_core',      s.vgmC6280Core.toDouble());
    audio.setEngineParam('midi', 'gain',       s.midiGain);
    audio.setEngineParam('midi', 'polyphony',  s.midiPolyphony.toDouble());
    audio.setEngineParam('midi', 'reverb',     s.midiReverb ? 1 : 0);
    audio.setEngineParam('midi', 'chorus',     s.midiChorus ? 1 : 0);
    audio.setEngineParam('midi', 'interp',     s.midiInterp.toDouble());

    // Amiga module formats playable by libopenmpt, libxmp AND UADE: route per
    // the user's preference (libopenmpt wins by default; libxmp claims them by
    // content, UADE at a low score, so the pin can flip it). An extension pin
    // only applies when the pinned engine claims the file — a .med libxmp
    // does not recognise still goes to the next one.
    final amigaPlugin = switch (s.amigaTrackerPlugin) {
      'uade' => 'uade',
      'xmp'  => 'libxmp',
      _      => 'libopenmpt',
    };
    for (final ext in ['mod', 'med', 'mmd0', 'mmd1', 'mmd2', 'mmd3', 'okt', 'digi']) {
      audio.setPreferredPlugin(ext, amigaPlugin);
    }
  }

  Future<void> _ensureUserId() async {
    final settings = UserSettings.instance;
    final existing = settings.userId;
    debugPrint('[AppShell] _ensureUserId existing=$existing '
        'token=${settings.hasAuthToken}');
    // The CREDENTIAL, not the uuid, decides whether we have an account. Since
    // migrations 188/189 the uuid proves nothing and no RPC takes it: an
    // install that predates the token has an id the server will no longer
    // answer to, so it needs a real registration like a fresh one.
    if (!settings.hasAuthToken) {
      final uuid = await RewampDb.registerUser();
      debugPrint('[AppShell] _ensureUserId registered=$uuid');
      if (uuid != null && uuid.isNotEmpty) {
        final replacedAnonymous = existing != null && existing != uuid;
        await settings.setUserId(uuid);
        if (replacedAnonymous) {
          // The old anonymous account still holds this device's server-side
          // library, and nothing can prove we own it any more (that is exactly
          // what the migration removed). The LOCAL library is intact, so
          // re-publish it under the new account rather than let the two drift.
          // A user with an email attached can instead sign back in, which
          // merges properly — this is the floor, not the ideal path.
          final n = await SyncService.instance.rebindLocalDataToCurrentAccount();
          debugPrint('[AppShell] account replaced ($existing → $uuid): '
              '$n library item(s) re-queued');
        }
      }
    }
    // First sync of the session, once the identity is known — for an EXISTING
    // install too, which is the normal case (an early return here left the
    // launch sync dead code: verified, nothing ran for 75 s).
    // Delayed: launch is already busy (engine init, splash, queue restore) and
    // nothing here is urgent.
    if (UserSettings.instance.userId != null) {
      SyncService.instance.nudge(delay: const Duration(seconds: 8));
      // The app starts foregrounded and `resumed` may already have fired before
      // the identity was known, so arm the heartbeat here too (idempotent).
      SyncService.instance.startPolling();
    }
  }

  Future<void> _onAlbumQueueAdd(List<SearchResult> tracks,
      {required bool atEnd, bool silent = false}) async {
    _exitRadio();
    final l10n = context.l10n;
    // Album PSF/TXTP livré en ARCHIVE sans tracklist serveur (jw_psf…): une
    // seule ligne, l'archive, et les vraies pistes n'existent qu'après
    // extraction — même étape que _startAlbumQueue. Sans elle la ligne unique
    // tombait dans la numérotation générique de _subsongEntries: « Album (1) »,
    // « Album (2) »… qui désignent toutes le MÊME fichier, donc la même piste.
    // Bornée à ce cas: les autres albums se résolvent piste par piste à la
    // lecture, et un ajout en masse ne doit pas télécharger chaque zip.
    if (RewampDb.isPsfArchiveAlbum(tracks)) {
      try {
        tracks = await RewampDb.ensureAlbumExtracted(tracks);
      } on DownloadCancelledException {
        return;
      }
      if (!mounted || tracks.isEmpty) return;
    }
    await _seedQueueWithCurrent(); // playing outside an empty queue — see it
    // Expand each track into its subsongs (matches _startAlbumQueue) so a
    // multi-subsong file within the album queues every subsong, not just one.
    final expanded = <SearchResult>[];
    for (final t in tracks) {
      expanded.addAll(_rotateToTopEntry(t, await _subsongEntries(t)));
    }
    // Plafond de la file TOTALE — même règle que _onLocalTracksQueueAdd:
    // tronqué et ANNONCÉ, jamais en silence.
    final room = kQueueLimit - _queue.length;
    if (expanded.length > room) {
      if (mounted) {
        AppSnack.show(context, l10n.queueLimitReached(kQueueLimit),
            duration: const Duration(seconds: 4));
      }
      if (room <= 0) return;
      expanded.removeRange(room, expanded.length);
    }
    // seq assigned in canonical (album/subsong) order first, so turning
    // shuffle back off can restore it — only the INSERTION order is shuffled.
    var items = [for (final s in expanded) _OnlineItem(s, _seq())];
    if (_shuffleEnabled) items = items.toList()..shuffle();
    if (atEnd) {
      _queue.addAll(items);
    } else {
      final insertAt = _queue.isEmpty ? 0 : (_queueIdx + 1).clamp(0, _queue.length);
      _queue.insertAll(insertAt, items);
      if (insertAt <= _queueIdx) _queueIdx += items.length;
    }
    _syncControllerQueue();
    _refreshQueueNav();
    if (!mounted || silent) return; // silent: bulk background appends (featured
    // play-all) don't want one snackbar per album — subsong expansion awaited,
    // the shell may also be gone by now.
    final label =
        atEnd ? l10n.shellAlbumQueuedAtEnd : l10n.shellAlbumQueuedNext;
    AppSnack.show(context, label, duration: const Duration(seconds: 2));
  }

  /// « Lire ensuite » / « Ajouter à la fin » pour des pistes LOCALES.
  ///
  /// Calqué sur [_onAlbumQueueAdd], à deux différences près: les pistes sont
  /// déjà DÉPLIÉES (tracksForLocalPaths a fait les sous-chansons, les archives
  /// et les M3U), et elles deviennent des _LocalItem et non des _OnlineItem.
  Future<void> _onLocalTracksQueueAdd(List<TrackRecord> tracks,
      {required bool atEnd, bool silent = false}) async {
    if (tracks.isEmpty) return;
    _exitRadio();
    final l10n = context.l10n;
    await _seedQueueWithCurrent(); // jouer hors d'une file vide — l'y remettre
    // Plafond de la file TOTALE: un ajout n'emmène la file au-delà de
    // kQueueLimit jamais en silence (le lot est tronqué et ça se dit).
    final room = kQueueLimit - _queue.length;
    if (tracks.length > room) {
      if (room <= 0) {
        if (mounted) {
          AppSnack.show(context, l10n.queueLimitReached(kQueueLimit),
              duration: const Duration(seconds: 4));
        }
        return;
      }
      tracks = tracks.sublist(0, room);
      if (mounted) {
        AppSnack.show(context, l10n.queueLimitReached(kQueueLimit),
            duration: const Duration(seconds: 4));
      }
    }
    // seq en ordre canonique d'abord, pour que couper le shuffle restaure
    // l'ordre; seule l'INSERTION est mélangée.
    var items = [for (final t in tracks) _LocalItem(t, _seq())];
    if (_shuffleEnabled) items = items.toList()..shuffle();
    if (atEnd) {
      _queue.addAll(items);
    } else {
      final insertAt = _queue.isEmpty ? 0 : (_queueIdx + 1).clamp(0, _queue.length);
      _queue.insertAll(insertAt, items);
      if (insertAt <= _queueIdx) _queueIdx += items.length;
    }
    _syncControllerQueue();
    _refreshQueueNav();
    if (!mounted || silent) return;
    AppSnack.show(context, l10n.shellTracksQueued(tracks.length),
        duration: const Duration(seconds: 2));
  }

  /// La feuille « Lire maintenant / ensuite / à la fin » est-elle ouverte pour
  /// un dépôt en cours, et ce qu'elle décidera. Un DEUXIÈME dépôt pendant
  /// qu'elle est affichée (deux glissers à la suite, un dossier puis un
  /// fichier) ne doit pas empiler une seconde feuille par-dessus la première:
  /// ses pistes rejoignent le lot, et le choix déjà demandé vaut pour tout.
  bool _dropChoiceOpen = false;
  final List<TrackRecord> _droppedBatch = [];

  /// Files handed to the app from outside the UI: dropped on the window, on
  /// the Dock icon, or opened with the Finder.
  ///
  /// Le geste POSE des fichiers, il ne dit pas QUAND les entendre — d'où la
  /// même feuille que partout ailleurs. Elle répond `now` d'elle-même quand il
  /// n'y a ni file ni lecture (rien à protéger, donc rien à demander), ce qui
  /// garde le comportement d'avant sur une app fraîchement lancée; et une
  /// feuille écartée n'enfile RIEN — c'est un refus, pas un « à la fin » par
  /// défaut.
  /// « Lire des fichiers » depuis l'onglet Local: le sélecteur d'OUVERTURE
  /// (écoute jetable), puis le MÊME routage qu'un dépôt sur la fenêtre —
  /// dépliage des archives et conteneurs, feuille « quand l'entendre », file.
  Future<void> _pickAndPlayLocalFiles(BuildContext _) async {
    final files = await pickLocalFilesToPlay();
    if (files.isEmpty) return;
    await _openLocalPaths(files);
  }

  /// « Lire un dossier »: joué TEL QUEL, sans import. ⚠️ Sur mobile,
  /// l'arborescence est recopiée PENDANT la portée de sécurité du sélecteur
  /// (materialiseFolder) — lire hors portée ne lève pas, ça rend une liste
  /// VIDE. Le dossier passe ENTIER au routeur, qui le parcourt et filtre son
  /// contenu comme n'importe quel geste en lot.
  Future<void> _pickAndPlayLocalFolder(BuildContext _) async {
    final dir = await withPickedFolder(OpenedFiles.materialiseFolder);
    if (dir == null || !mounted) return;
    await _openLocalPaths([dir]);
  }

  /// Un DÉPÔT venu du Finder, portée de sécurité comprise.
  ///
  /// ⚠️ macOS sandbox: un élément déposé HORS du conteneur n'est lisible que
  /// pendant la portée ouverte par son signet (`extraAppleBookmark`), et
  /// l'oubli ne LÈVE PAS — il rend une énumération VIDE. Pour un fichier, la
  /// permission implicite du dépôt suffisait, ce qui masquait le trou; pour un
  /// DOSSIER, c'est le parcours qui la réclame, et le dépôt d'un dossier ne
  /// donnait donc jamais rien. Même leçon que le sélecteur de dossier iOS
  /// (`withPickedFolder`): ouvrir la portée, travailler, refermer.
  ///
  /// ⚠️ La portée d'un DOSSIER n'est PAS refermée: les pistes qu'on vient d'y
  /// trouver ne sont lues qu'ensuite, à la lecture — la refermer ici rendrait
  /// la file injouable. Elle meurt avec le processus, comme le sélecteur iOS
  /// le fait quand l'appelant n'a pas de fin franche.
  Future<void> _openDroppedItems(List<DropItem> items) async {
    final opened = <Uint8List>[];
    final keep   = <Uint8List>[];
    for (final it in items) {
      final bm = it.extraAppleBookmark;
      if (bm == null || bm.isEmpty) continue;
      final ok = await DesktopDrop.instance
          .startAccessingSecurityScopedResource(bookmark: bm);
      if (!ok) continue;
      (FileSystemEntity.isDirectorySync(it.path) ? keep : opened).add(bm);
    }
    try {
      final received = [for (final f in items) f.path];
      final ordered  = displayOrderForDrop(received);
      // Ordre reçu du presse-papiers vs ordre rejoué: c'est ce qui sépare
      // « Finder livre dans le désordre » d'un désordre fait APRÈS nous.
      if (kDebugMode) {
        debugPrint('[drop] received: ${received.map(p.basename).join(' | ')}');
        if (!listEquals(received, ordered)) {
          debugPrint('[drop] reordered: ${ordered.map(p.basename).join(' | ')}');
        }
      }
      await _openLocalPaths(ordered);
    } finally {
      for (final bm in opened) {
        await DesktopDrop.instance
            .stopAccessingSecurityScopedResource(bookmark: bm);
      }
    }
  }

  /// Une ligne de commande du bureau (cli_options.dart), fichiers déjà
  /// filtrés sur l'existence.
  Future<void> _runCliCommand(CliCommand cmd) async {
    if (!mounted) return;
    switch (cmd.remote) {
      case CliRemote.playPause:
        _controller.togglePlay();
      case CliRemote.nextTrack:
        await _controller.goNext();
      case CliRemote.prevTrack:
        await _controller.goPrev();
      case CliRemote.stop:
        _controller.stop();
      case null:
        break;
    }
    // Le mini lecteur n'a pas besoin du morceau: on y passe AVANT de charger
    // (au démarrage, la fenêtre rétrécit tout de suite). Le lecteur, si.
    if (cmd.mini) await _applyCliDisplay(cmd);
    await _runCliFiles(cmd);
    if (!cmd.mini) await _applyCliDisplay(cmd);
  }

  Future<void> _runCliFiles(CliCommand cmd) async {
    if (cmd.files.isEmpty || !mounted) return;
    // Un numéro de sous-chanson veut dire « joue CELLE-LÀ »: sans placement,
    // pas de feuille à quoi le soumettre.
    final placement = cmd.subsong != null && cmd.placement == CliPlacement.ask
        ? CliPlacement.now
        : cmd.placement;
    // Sans option de placement, la ligne de commande est un fichier ouvert
    // DEPUIS le système (c'est ainsi que Windows et Linux livrent un
    // double-clic): réglage « Fichier ouvert depuis le système ».
    if (placement == CliPlacement.ask) {
      await _openExternalPaths(cmd.files, shuffle: cmd.shuffle);
      return;
    }
    await _openLocalPaths(
      cmd.files,
      forced: switch (placement) {
        CliPlacement.ask  => null,
        CliPlacement.now  => PlayChoice.now,
        CliPlacement.next => PlayChoice.next,
        CliPlacement.end  => PlayChoice.end,
      },
      shuffle: cmd.shuffle,
      subsong: cmd.subsong,
    );
  }

  /// `--mini`, `--viz`, `--fullscreen`, `--search`, APRÈS les fichiers (le
  /// lecteur ne s'ouvre que sur un morceau courant). `--mini` l'emporte —
  /// la coquille est alors hors scène — et `--viz`/`--fullscreen` n'y
  /// choisissent que le mode visualiseur; sinon on sort du mini lecteur, et
  /// `--search` l'emporte sur le lecteur.
  Future<void> _applyCliDisplay(CliCommand cmd) async {
    if (!cmd.hasDisplay || !mounted) return;
    final mini = MiniWindow.instance;
    final wantsViz = cmd.viz || cmd.fullscreen;
    if (cmd.mini) {
      await _enterMiniAndReveal(viz: wantsViz);
      return;
    }
    if (mini.isMini) await mini.exit();
    if (!mounted) return;
    final q = cmd.search;
    if (q != null) {
      _closePlayerOverlay();
      final i = ShellTab.search.index;
      _navKeys[i].currentState?.popUntil((r) => r.isFirst);
      if (_index != i) setState(() => _index = i);
      _searchQueryRequest.value = ((_searchQueryRequest.value?.$1 ?? 0) + 1, q);
      return;
    }
    if (!wantsViz || _controller.filePath == null) return;
    UserSettings.instance.showVisualizer = true;
    if (cmd.fullscreen) PlayerViewRequests.instance.requestVizFullscreen();
    if (!_playerOpen) _openFullPlayer();
  }

  /// Passe en mini lecteur ([viz] null = le mode retenu), puis révèle la
  /// fenêtre qu'un démarrage à froid a gardée invisible (`--mini` ou le
  /// réglage « Au démarrage ») — sans effet si elle est déjà visible.
  Future<void> _enterMiniAndReveal({bool? viz}) async {
    final mini = MiniWindow.instance;
    try {
      if (!mini.available) return;
      if (viz != null) await mini.setVizMode(viz);
      if (!mini.isMini && mounted) {
        await mini.enter(MediaQuery.sizeOf(context));
      }
      // Une image dessinée à la NOUVELLE taille avant d'apparaître.
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
    } finally {
      unawaited(revealLaunchWindow());
    }
  }

  // Fichiers ouverts DEPUIS le système quand le réglage décide d'avance: ceux
  // arrivés à moins de [_kExternalGather] d'écart font UN lot. ⚠️ Sélectionner
  // dix fichiers dans l'Explorateur et appuyer sur Entrée lance DIX processus
  // (un par fichier, verbe « %1 »), qui transmettent chacun le leur: avec
  // « Lire tout de suite » chaque arrivée remplaçait la file et seul le
  // dernier restait. Le Finder, lui, livre une sélection en UN événement.
  static const _kExternalGather = Duration(milliseconds: 500);
  final List<List<String>> _externalPending = [];
  Timer? _externalTimer;
  Completer<void>? _externalDone;
  bool _externalShuffle = false;
  DateTime? _externalNowAt;

  /// Se termine quand le lot qui contient [paths] a été traité — l'appelant
  /// (ligne de commande) enchaîne l'affichage sur un morceau CHARGÉ.
  Future<void> _openExternalPaths(List<String> paths, {bool shuffle = false}) {
    if (paths.isEmpty) return Future.value();
    final preset = playChoiceFor(UserSettings.instance.playStartExternal);
    if (preset == null) {
      // « Demander »: la feuille, dont la fenêtre ouverte RASSEMBLE déjà les
      // arrivées suivantes (_dropChoiceOpen).
      return _openLocalPaths(paths, askSheet: true, shuffle: shuffle);
    }
    _externalPending.add(paths);
    _externalShuffle |= shuffle;
    _externalTimer?.cancel();
    _externalTimer = Timer(_kExternalGather, _flushExternalOpen);
    return (_externalDone ??= Completer<void>()).future;
  }

  Future<void> _flushExternalOpen() async {
    final groups = List<List<String>>.of(_externalPending);
    final done = _externalDone;
    final shuffle = _externalShuffle;
    _externalPending.clear();
    _externalDone = null;
    _externalShuffle = false;
    try {
      await _runExternalBatch(groups, shuffle);
    } finally {
      done?.complete();
    }
  }

  Future<void> _runExternalBatch(List<List<String>> groups, bool shuffle) async {
    if (groups.isEmpty || !mounted) return;
    // Plusieurs invocations: leur ordre d'arrivée ne veut rien dire, on range
    // comme le Finder (par dossier, puis par nom). Une seule: son ordre à elle.
    final paths = groups.length == 1
        ? groups.first
        : displayOrderForDrop([for (final g in groups) ...g]);
    var action = playChoiceFor(UserSettings.instance.playStartExternal) ??
        PlayChoice.now;
    // Un retardataire de la même sélection (lot déjà parti) ne remplace pas
    // ce qu'on vient de lancer: il le complète.
    final now = DateTime.now();
    if (action == PlayChoice.now &&
        _externalNowAt != null &&
        now.difference(_externalNowAt!) < const Duration(seconds: 3)) {
      action = PlayChoice.end;
    }
    if (action == PlayChoice.now) _externalNowAt = now;
    await _openLocalPaths(paths,
        forced: action, preset: true, shuffle: shuffle);
  }

  /// [forced] non nul (ligne de commande) saute la feuille de choix; il ne
  /// rejoint pas non plus un lot de dépôt en cours, qui a la sienne.
  /// [subsong] (1-based) choisit une entrée d'un fichier UNIQUE: départ de la
  /// file pour `now`, seule entrée ajoutée sinon. [shuffle] mélange le lot
  /// (ignoré avec [subsong], qui désigne une position).
  ///
  /// Sans [forced], le réglage « Toucher un morceau dans l'app » peut décider
  /// d'avance (dépôt, sélecteur, navigateur local…), sauf [askSheet] ou un
  /// appui long ([withPlayChoiceSheet]). [preset]: [forced] vient d'un
  /// RÉGLAGE et non d'une option explicite — « ensuite / à la fin » sans rien
  /// en cours veut alors dire « lire », comme la feuille le décide.
  /// Une piste touchée DANS une archive (écran « archive comme dossier »):
  /// l'archive est dépliée et entre dans la file en entier, la lecture part
  /// de cette piste — comme un album dont on touche un morceau. « Ensuite » /
  /// « à la fin » n'ajoutent que la piste touchée (et ses sous-chansons).
  Future<void> _openLocalArchiveAt(String archive, String memberRel) async {
    if (!mounted) return;
    var choice = playChoiceFor(UserSettings.instance.playStartInApp);
    final placement = takeQueuePlacement();
    if (placement != null) choice = placement ? PlayChoice.end : PlayChoice.next;
    if (choice == null || playChoiceSheetForced) {
      choice = await showPlayChoiceSheet(context,
          title: memberRel.split('/').last);
      if (choice == null || !mounted) return;
    }
    if (choice != PlayChoice.now && _queue.isEmpty && !_controller.hasFile) {
      choice = PlayChoice.now;
    }
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    var tracks = const <TrackRecord>[];
    LocalOps.instance.begin(LocalOpKind.open,
        name: p.basename(archive), phase: LocalOpPhase.copying);
    try {
      final paths = await LocalRoots.instance.materialize([archive]);
      if (paths.isNotEmpty) {
        LocalOps.instance.phase(LocalOpPhase.extracting);
        tracks = await tracksForLocalPath(paths.first, controller: _controller);
      }
    } catch (e) {
      debugPrint('[queue] archive $archive: $e');
    } finally {
      LocalOps.instance.end();
    }
    if (!mounted) return;
    if (tracks.isEmpty) {
      AppSnack.showOn(messenger, l10n.homeArchiveEmpty,
          duration: const Duration(seconds: 2));
      return;
    }
    final member = joinPortable(
        await RewampDb.localArchiveCacheDir(archive), memberRel);
    if (!mounted) return;
    final start = tracks.indexWhere((t) => p.equals(t.filePath, member));
    _exitRadio();
    _exitStation();
    if (choice == PlayChoice.now) {
      await _startLocalTrackQueue(context, tracks,
          startIndex: start < 0 ? null : start);
      return;
    }
    final only = start < 0
        ? tracks
        : [for (final t in tracks) if (p.equals(t.filePath, member)) t];
    await _onLocalTracksQueueAdd(only,
        atEnd: choice != PlayChoice.next, silent: true);
    if (!mounted) return;
    AppSnack.showOn(messenger, l10n.shellTracksQueued(only.length),
        duration: const Duration(seconds: 2));
  }

  /// Dépliages d'archive en cours, par entrée: la préparation du morceau
  /// suivant et la lecture peuvent demander la même en même temps.
  final _archiveExpanding = <_LocalItem, Future<void>>{};

  /// Remplace dans la file l'entrée [item] — une archive pas encore dépliée
  /// (isDeferredArchiveTrack) — par ses pistes. Une archive vide, illisible
  /// ou injoignable QUITTE la file: la laisser ferait buter la lecture dessus
  /// à chaque passage. L'entrée se retrouve par IDENTITÉ, pas par position:
  /// la file a pu bouger pendant la copie et l'extraction.
  //
  // ⚠️ Le rappel de `whenComplete` est un BLOC, pas une flèche: `remove` rend
  // la valeur retirée, c'est-à-dire CE futur, et `whenComplete` attend tout
  // futur que son rappel renvoie — il s'attendait donc lui-même, pour
  // toujours. L'archive était bien dépliée dans la file, mais « suivant » ne
  // chargeait jamais sa première piste.
  Future<void> _expandDeferredArchive(_LocalItem item) =>
      _archiveExpanding[item] ??= _expandDeferredArchiveNow(item)
          .whenComplete(() {
        _archiveExpanding.remove(item);
      });

  Future<void> _expandDeferredArchiveNow(_LocalItem item) async {
    final archive = item.track.filePath;
    var tracks = const <TrackRecord>[];
    final ops = LocalOps.instance;
    ops.begin(LocalOpKind.open,
        name: p.basename(archive), phase: LocalOpPhase.copying);
    try {
      final paths = await LocalRoots.instance.materialize([archive]);
      if (paths.isNotEmpty) {
        ops.phase(LocalOpPhase.extracting);
        tracks = await tracksForLocalPath(paths.first, controller: _controller);
      }
    } catch (e) {
      debugPrint('[queue] archive $archive: $e');
    } finally {
      ops.end();
    }
    final i = _queue.indexWhere((q) => identical(q, item));
    if (i < 0) return; // retirée de la file entre-temps
    (tracks, _) = filterQueueSubsongs(tracks, null,
        minMs: minSubsongMs,
        fileKey: (t) => t.filePath,
        durationMs: (t) =>
            t.durationS == null ? null : (t.durationS! * 1000).round());
    // Radio de fichiers locaux: l'archive n'apporte qu'UNE de ses pistes.
    if (item.radio) {
      tracks = pickOnePerSource(tracks,
          sourceKey: (_) => archive, minMs: minSubsongMs);
    }
    // Le plafond de la file vaut ici aussi: l'archive comptait pour UNE
    // entrée, ses pistes ne doivent pas l'emmener au-delà. Annoncé, comme
    // partout (une archive qui n'a plus de place quitte la file).
    final room = kQueueLimit - (_queue.length - 1);
    if (tracks.length > room) {
      tracks = tracks.sublist(0, room < 0 ? 0 : room);
      if (mounted) {
        AppSnack.show(context, context.l10n.queueLimitReached(kQueueLimit),
            duration: const Duration(seconds: 4));
      }
    }
    _queue.replaceRange(i, i + 1, [
      for (final t in tracks) item.inheritOrigin(_LocalItem(t, _seq())),
    ]);
    // Une entrée AVANT la piste en cours qui change de taille la décale.
    if (i < _queueIdx) {
      _queueIdx += tracks.length - 1;
      _controller.updateQueueIdx(_queueIdx);
    }
    _syncControllerQueue();
    _refreshQueueNav();
  }

  /// D'où vient une piste locale, pour n'en garder qu'une par source: l'archive
  /// dont elle est sortie (dossier lié, ou archive simplement ouverte), sinon
  /// son fichier — les sous-chansons d'un module partagent son chemin.
  String _localSourceKey(TrackRecord t) {
    final linked = LocalRoots.instance.archiveOfMember(t.filePath);
    if (linked != null) return linked;
    final cache = LibraryRoots.archiveCache;
    if (cache != null && p.isWithin(cache, t.filePath)) {
      return p.join(cache, p.split(p.relative(t.filePath, from: cache)).first);
    }
    return t.filePath;
  }

  Future<void> _openLocalPaths(List<String> pathsIn,
      {PlayChoice? forced,
      bool shuffle = false,
      int? subsong,
      bool askSheet = false,
      bool preset = false}) async {
    if (pathsIn.isEmpty || !mounted) return;
    // Sous flatpak, un chemin du portail Documents ne montre QUE le fichier
    // choisi: on reprend le vrai chemin, lisible, pour que les compagnons
    // (TFMX smpl.*, .psflib…) soient trouvés. Sans effet ailleurs.
    pathsIn = await resolvePortalPaths(pathsIn);
    if (!mounted) return;
    // Banques FM (.wopl / .wopn): pas de la musique — importées et choisies
    // pour leur moteur, jamais dans la file. Ici, l'entonnoir de TOUTES les
    // ouvertures (dépôt, double-clic, « Ouvrir avec », ligne de commande,
    // sélecteur), AVANT la feuille de choix: la feuille ne demande pas QUAND
    // entendre une banque.
    if (pathsIn.any(isFmBankFileName)) {
      await importFmBanks(ScaffoldMessenger.of(context), context.l10n,
          [for (final p in pathsIn) if (isFmBankFileName(p)) p]);
      pathsIn = [for (final p in pathsIn) if (!isFmBankFileName(p)) p];
      if (pathsIn.isEmpty || !mounted) return;
    }
    // « … → ensuite / à la fin » (withQueuePlacement) passe avant le réglage;
    // `preset`: sans rien en cours, il devient « lire ».
    final placement = takeQueuePlacement();
    if (forced == null && placement != null) {
      forced = placement ? PlayChoice.end : PlayChoice.next;
      preset = true;
    }
    if (forced == null && !askSheet && !playChoiceSheetForced) {
      forced = playChoiceFor(UserSettings.instance.playStartInApp);
      preset = forced != null;
    }
    if (preset &&
        forced != PlayChoice.now &&
        _queue.isEmpty &&
        !_controller.hasFile) {
      forced = PlayChoice.now;
    }
    // Dossiers liés: mis en scène (Android) / descendus (iOS) AVANT tout —
    // la suite lit les fichiers (sonde, M3U, sous-chansons).
    //
    // Plusieurs archives dans le lot: seule la première est ouverte ici, les
    // autres entrent dans la file comme UNE entrée chacune, dépliée à son
    // tour (splitLazyArchives) — ni copiées ni dépliées d'avance.
    final l10n      = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final tracks = <TrackRecord>[];
    for (final part in splitLazyArchives(pathsIn)) {
      if (part is String) {
        tracks.add(deferredArchiveTrack(part));
        continue;
      }
      // Une archive dans ce qu'on ouvre tout de suite: le bandeau la nomme
      // dès la COPIE (Android la recopie du dossier lié avant de la déplier),
      // l'attente n'est jamais muette.
      final run = part as List<String>;
      final shown = run.where(isLocalArchivePath).firstOrNull;
      if (shown != null) {
        LocalOps.instance.begin(LocalOpKind.open,
            name: p.basename(shown), phase: LocalOpPhase.copying);
      }
      try {
        final paths = await LocalRoots.instance.materialize(run);
        if (!mounted) return;
        if (paths.isEmpty) continue;
        if (shown != null) LocalOps.instance.phase(LocalOpPhase.extracting);
        tracks.addAll(await tracksForLocalPaths(
          paths,
          controller: _controller,
          // Un dépôt filtre TOUJOURS, à un fichier comme à cent: le filtre
          // doit passer AVANT la feuille de choix, sinon on demande où ranger
          // une pochette. Rien ne reste ⇒ `nothingPlayable` le dit.
          filterCandidates: true,
          report: (n) => AppSnack.showOn(messenger, switch (n) {
            LocalOpenNotice.extractingArchive  => l10n.homeExtractingArchive,
            LocalOpenNotice.archiveEmpty       => l10n.homeArchiveEmpty,
            LocalOpenNotice.playlistUnreadable => l10n.homePlaylistUnreadable,
            LocalOpenNotice.presetsImported    => l10n.pmPresetsImported,
            LocalOpenNotice.nothingPlayable    => l10n.homeNothingPlayable,
          }, duration: const Duration(seconds: 2)),
        ));
      } finally {
        if (shown != null) LocalOps.instance.end();
      }
      if (!mounted) return;
    }
    if (!mounted || tracks.isEmpty) return;

    if (forced != null) {
      var batch = List<TrackRecord>.of(tracks);
      int? start;
      if (subsong != null &&
          batch.map((t) => t.filePath).toSet().length == 1) {
        start = (subsong - 1).clamp(0, batch.length - 1);
        if (forced != PlayChoice.now) batch = [batch[start]];
      } else if (shuffle) {
        batch.shuffle();
      }
      _exitRadio();
      _exitStation();
      if (forced == PlayChoice.now) {
        await _startLocalTrackQueue(context, batch, startIndex: start);
        return;
      }
      await _onLocalTracksQueueAdd(batch,
          atEnd: forced != PlayChoice.next, silent: true);
      if (!mounted) return;
      AppSnack.showOn(messenger, l10n.shellTracksQueued(batch.length),
          duration: const Duration(seconds: 2));
      return;
    }

    if (_dropChoiceOpen) {
      _droppedBatch.addAll(tracks);
      return;
    }
    _droppedBatch
      ..clear()
      ..addAll(tracks);

    PlayChoice? choice;
    _dropChoiceOpen = true;
    try {
      // Le compte annoncé est celui que la FILE recevra: le seuil des
      // sous-chansons trop courtes (Réglages → Lecture) s'applique au
      // remplissage, et la feuille annonçait la liste d'AVANT — « 66
      // morceaux » pour un .rsn dont la file en reçoit 58 (Super Mario World:
      // jingles « Player Down », « Fade Out! »…). Même fonction, même entrée
      // que _startLocalTrackQueue, donc le même nombre.
      final (kept, _) = filterQueueSubsongs(tracks, null,
          minMs: minSubsongMs,
          fileKey: (t) => t.filePath,
          durationMs: (t) =>
              t.durationS == null ? null : (t.durationS! * 1000).round());
      final skipped = tracks.length - kept.length;
      choice = await showPlayChoiceSheet(
        context,
        title: tracks.length == 1
            ? tracks.first.displayTitle
            // Même libellé que le sélecteur de fichiers pour le même cas.
            : skipped > 0
                ? '${l10n.albumTrackCount(kept.length)} · '
                    '${l10n.playChoiceSkippedShort(skipped)}'
                : l10n.albumTrackCount(tracks.length),
      );
    } finally {
      _dropChoiceOpen = false;
    }
    // Relu APRÈS la feuille: il a pu grossir pendant qu'elle était ouverte.
    final batch = List<TrackRecord>.of(_droppedBatch);
    _droppedBatch.clear();
    if (choice == null || batch.isEmpty || !mounted) return;

    _exitRadio();
    _exitStation();
    switch (choice) {
      case PlayChoice.now:
        await _startLocalTrackQueue(context, batch);
        return;
      case PlayChoice.next:
        await _onLocalTracksQueueAdd(batch, atEnd: false, silent: true);
      // `open` n'est pas proposé ici (pas d'openLabel): un dépôt n'a pas
      // d'écran de détail où aller.
      case PlayChoice.end:
      case PlayChoice.open:
        await _onLocalTracksQueueAdd(batch, atEnd: true, silent: true);
    }
    if (!mounted) return;
    // Le compte RÉEL, pas celui montré par la feuille: un dépôt arrivé
    // entre-temps a rejoint le lot.
    AppSnack.showOn(messenger, l10n.shellTracksQueued(batch.length),
        duration: const Duration(seconds: 2));
  }

  /// A track can be PLAYING while [_queue] is empty: the single-file play
  /// paths (_onSingleLocalFileReady, rail single fallbacks) clear the queue
  /// and play OUTSIDE it. A later "Lire ensuite / à la fin" would then land
  /// alone in the empty queue — reading as if it had REPLACED the current
  /// track, and "next" would jump into the insert instead of after it. Seed
  /// the queue with the playing track first, so inserts go after it.
  Future<void> _seedQueueWithCurrent() async {
    if (_queue.isNotEmpty || !_controller.hasFile) return;
    final path = _controller.filePath;
    if (path == null || path.isEmpty) return;
    final sub = _controller.subsongIdx;
    TrackRecord? row;
    try {
      row = (await LocalDb.instance.getTracksForFile(path))
          .where((t) => t.subsongIdx == sub)
          .firstOrNull;
    } catch (_) {}
    row ??= TrackRecord(
      id:         '',
      filePath:   path,
      entryPath:  '',
      subsongIdx: sub,
      title:      _controller.displayTitle,
      artist:     _controller.currentArtist,
      metaAlbum:  _controller.currentAlbum,
      albumId:    _controller.currentAlbumId,
      onlineId:   _controller.currentOnlineId,
      source:     _controller.currentOnlineId != null ? 'online' : 'local',
      isFavorite: false,
      inLibrary:  false,
      playCount:  0,
    );
    _queue.add(_LocalItem(row, _seq()));
    _queueIdx = 0;
    _controller.updateQueueIdx(0);
  }

  /// Queue-add for LOCAL rows (rail popups): the files are already on disk,
  /// so unlike [_onQueueAdd] there is nothing to download. Same insertion
  /// semantics: next = right after the playing index, end = appended; empty
  /// queue and nothing playing = just start them.
  Future<void> _onLocalQueueAdd(List<TrackRecord> tracks,
      {required bool atEnd}) async {
    if (tracks.isEmpty) return;
    _exitRadio();
    final l10n = context.l10n;
    if (_queue.isEmpty && !_controller.hasFile) {
      await _startLocalTrackQueue(context, tracks);
      return;
    }
    await _seedQueueWithCurrent();
    var items = [for (final t in tracks) _LocalItem(t, _seq())];
    if (_shuffleEnabled) items = items.toList()..shuffle();
    if (atEnd) {
      _queue.addAll(items);
    } else {
      final insertAt =
          _queue.isEmpty ? 0 : (_queueIdx + 1).clamp(0, _queue.length);
      _queue.insertAll(insertAt, items);
      if (insertAt <= _queueIdx) _queueIdx += items.length;
    }
    _syncControllerQueue();
    _refreshQueueNav();
    if (!mounted) return;
    AppSnack.show(
        context,
        tracks.length == 1
            ? (atEnd
                ? l10n.shellTrackQueuedAtEnd(tracks.first.displayTitle)
                : l10n.shellTrackQueuedNext(tracks.first.displayTitle))
            : (atEnd ? l10n.shellAlbumQueuedAtEnd : l10n.shellAlbumQueuedNext),
        duration: const Duration(seconds: 2));
  }

  Future<void> _onQueueAdd(SearchResult r, {required bool atEnd}) async {
    _exitRadio();
    final l10n      = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final label     = atEnd ? l10n.shellAddingToQueue : l10n.shellAddingNext;

    // Show a persistent loading bar while downloading.
    AppSnack.showOn(messenger, label, duration: const Duration(seconds: 30));

    try {
      // Ensure file (or archive) is present locally before inserting.
      await RewampDb.downloadToLibrary(r);
    } on DownloadCancelledException {
      // The user pressed ✕ on the banner: not a failure, and saying so would
      // be reporting their own gesture back at them.
      messenger.clearSnackBars();
      return;
    } catch (e) {
      messenger.clearSnackBars();
      AppSnack.showOn(messenger, netErrorMessageOrNull(l10n, e) ?? l10n.shellDownloadFailed(e.toString()), duration: const Duration(seconds: 4));
      return;
    }

    messenger.clearSnackBars();

    if (!mounted) return; // the download above was awaited
    if (_queue.isEmpty && !_controller.hasFile) {
      _startAlbumQueue(context, [r]);
      return;
    }
    await _seedQueueWithCurrent(); // playing outside an empty queue — see it

    // Multi-subsong file: queue every subsong (matches _startAlbumQueue).
    final expanded = _rotateToTopEntry(r, await _subsongEntries(r));
    var items = [for (final s in expanded) _OnlineItem(s, _seq())];
    if (_shuffleEnabled) items = items.toList()..shuffle();
    if (atEnd) {
      // « À la fin » = à la fin de ce que l'utilisateur a choisi: ce que le ∞
      // a ajouté reste derrière (Apple Music fait pareil).
      _queue.insertAll(_autoplayTailStart(), items);
    } else {
      final insertIdx = _queue.isEmpty ? 0 : (_queueIdx + 1).clamp(0, _queue.length);
      _queue.insertAll(insertIdx, items);
      if (insertIdx <= _queueIdx) _queueIdx += items.length;
    }
    _syncControllerQueue();
    _refreshQueueNav();
    AppSnack.showOn(messenger, atEnd
          ? l10n.shellTrackQueuedAtEnd(r.displayTitle)
          : l10n.shellTrackQueuedNext(r.displayTitle), duration: const Duration(seconds: 2));
  }

  void _onFileReady(
    String path,
    String label, {
    String? artist,
    List<String>? artistNames,
    List<String>? artistIds,
    String? album,
    String? albumId,
    String? formatExt,
    String? onlineId,
    String? artworkUrl,
    String? artworkTargetDir,
    int subsongIdx = 0,
    double? durationS,
    int? subsongCount,
  }) {
    _playingContainer = null; // standalone single-file play, not a container
    // The file may simply not be HERE. An account syncs its history and its
    // library between devices, so a row can name a track this device never
    // downloaded - and this path used to hand that path straight to the
    // decoder, which failed with a "format" error for a file it never read.
    //
    // The check lives in THIS funnel rather than in one of its callers: every
    // screen that plays a known file goes through here (library, playlists,
    // recents, search history, an .m3u entry), and putting it upstream would
    // have covered exactly the one screen it was written for. Free for the
    // normal case - a download that just finished leaves the file right there.
    if (_recoverMissingFile(
      path:       path,
      label:      label,
      onlineId:   onlineId,
      artist:     artist,
      album:      album,
      albumId:    albumId,
      formatExt:  formatExt,
      artworkUrl: artworkUrl,
      subsongIdx: subsongIdx,
    )) {
      return;
    }
    _controller.loadFile(
      path,
      label,
      subsongIdx:       subsongIdx,
      artist:           artist,
      artistNames:      artistNames,
      artistIds:        artistIds,
      metaAlbum:        album,
      metaAlbumId:      albumId,
      formatExt:        formatExt,
      subsongCount:     subsongCount,
      onlineId:         onlineId,
      source:           onlineId != null ? 'online' : 'local',
      artworkUrl:       artworkUrl,
      artworkTargetDir: artworkTargetDir,
      durationS:        durationS,
      recordAsAlbum:    false,
    );
    if (onlineId != null) {
      // Online file: derive collection + platform from the reliable on-disk path.
      final (col, plat) = _albumContextFromPath(path, formatExt);
      // forPath: cette origine a été calculée APRÈS un await; sans ça, une
      // réponse en retard repeint la ligne du morceau SUIVANT (mig 55).
      _controller.setAlbumContext(
          collectionSlug: col, platformName: plat, forPath: path);
    } else if (album != null) {
      // Pour CE fichier: loadFile vient seulement d'être demandé, et
      // `_controller.filePath` désigne encore le morceau précédent.
      _lookupAlbumContext(album, forPath: path);
    }
  }

  /// Forces a re-download of the CURRENT single online file (player options →
  /// "re-download"): re-resolve its current server URL, delete the local copy,
  /// and refetch + replay in place. For single-song direct files only — the
  /// player gates the option on that (see _canRedownload).
  Future<void> _redownloadCurrentTrack() async {
    final id      = _controller.currentOnlineId;
    final oldPath = _controller.filePath;
    if (id == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final s = (await RewampDb.getSongContext(id))?.song;
    if (s == null || s.downloadUrl == null || s.downloadUrl!.isEmpty) {
      // Album-archive member / no direct URL → can't refetch a single file.
      AppSnack.showOn(messenger, l10n.playerRedownloadUnavailable);
      return;
    }
    _controller.stop();
    // Table rase AVANT de refetcher: fichier(s), compagnons, pochette (disque +
    // bitmap décodé), lignes `tracks`/`recent_albums` et url de provenance —
    // « Re-télécharger » est le seul geste par lequel l'utilisateur peut dire
    // « ce que j'ai est périmé », et il ne vaut que s'il efface TOUT ce qui
    // décrit l'ancienne copie. Ce qu'il ne touche pas: le ♥, l'appartenance à
    // la bibliothèque et l'historique d'écoute.
    await RewampDb.purgeBeforeRedownload(s,
        currentPath: oldPath, artworkUrl: _controller.artworkUrl);
    if (!mounted) return;
    await downloadAndPlay(context, s, _onFileReady);
    // ⚠️ The bare funnel does not ask for a SID's server info (durations,
    // STIL) — its usual callers do. Without this, the cache the purge just
    // emptied stayed empty: default length, no cover credits in the panel.
    await _controller.loadSettled; // filePath names the new file only then
    final path = _controller.filePath;
    if (path != null && _kSidExts.contains(_pathExt(path).toLowerCase())) {
      _applyLocalSidMeta(path);
    }
  }

  void _downloadLibraryTrack(BuildContext ctx, LibraryItem item) {
    // Track library rows are keyed by libraryRefId = '<onlineId>?subsong=<idx>'
    // (so each subsong is its own favourite). The DB tracks table stores the
    // BARE online id — split the key back apart, else getTrackByOnlineId never
    // matches (cache miss → slow path) and the subsong index is lost (always
    // played track 0).
    final (songId, parsedIdx) = splitLibraryRefId(item.refId);
    final subsongIdx = parsedIdx ?? 0;
    final r = SearchResult(
      songId:      songId,
      collection:  item.collectionSlug ?? '',
      title:       item.name,
      filename:    item.filename ?? item.name,
      album:       item.album,
      albumId:     item.albumId,
      formatExt:   item.formatExt ?? '',
      downloadUrl: item.downloadUrl,
      fileSize:    0,
      year:        null,
      totalCount:  0,
      artistNames: item.artist != null ? [item.artist!] : [],
      platform:    item.platformName,
      artworkUrl:  item.artworkUrl,
      subsongIdx:  subsongIdx,
    );
    // Single-track play: clear any leftover queue first — the cached replay
    // path (_onSingleLocalFileReady) does, but this download path didn't, so
    // a stale 19-subsong queue from an earlier album play stayed attached to
    // the newly played library track.
    _exitStation();
    _queue.clear();
    _queueIdx = -1;
    _controller.clearQueue();
    _refreshQueueNav();
    _downloadAndPlayOnline(ctx, r);
  }

  /// Origine (collection/plateforme) d'un album, cherchée en base — donc de
  /// façon ASYNCHRONE, et c'est tout le problème: la réponse arrive quand elle
  /// arrive, et `setAlbumContext` l'écrit sur le morceau COURANT, pas sur celui
  /// qui l'a demandée. Enchaîner Commando (C64) puis Monkey Island (Amiga)
  /// suffisait à estampiller « c64 » sur une ligne du module Amiga — et comme
  /// l'écriture d'origine est en COALESCE, la valeur fausse restait, servait le
  /// placeholder C64 au morceau suivant, et se réinstallait à chaque relance
  /// depuis « écoutés récemment ». La demande est donc DATÉE par le morceau qui
  /// jouait quand elle est partie, et abandonnée s'il a changé.
  void _lookupAlbumContext(String albumName, {required String forPath}) {
    LocalDb.instance.getLibraryAlbum(albumName).then((li) {
      if (li == null) return;
      _controller.setAlbumContext(
        collectionSlug: li.collectionSlug,
        platformName:   li.platformName,
        forPath:        forPath,
      );
    });
  }

  /// Infers (collection, platform) from an online file's on-disk path:
  ///   `online/<collection>/<artist>/<platform|formatExt>/<album>/<file>`
  /// The level-3 segment is the platform OR the format ext (see
  /// RewampDb._dirSegments) — it's a platform only when it isn't the format ext.
  /// This is the reliable source: the path is always present, unlike the
  /// library row (which may be missing or have a null platform).
  ///
  /// Album-grain zip collections use a flattened, artist-free layout
  /// (`online/<collection>/<albumKey>/<file>`) — no platform segment there, so
  /// return only the collection (idx+3 would be the filename).
  (String?, String?) _albumContextFromPath(String path, String? formatExt) {
    final parts = path.split(p.separator);
    final idx   = parts.indexOf('online');
    if (idx < 0) return (null, null);
    String? col;
    String? plat;
    if (idx + 1 < parts.length) col = parts[idx + 1];
    if (col != null && collectionIsAlbumGrain(col.toLowerCase())) {
      return (col, null);
    }
    // Layout par ALBUM (online/<col>/<albumId>/…, albums identifiés hors
    // album-grain): pas de segment artiste/plateforme — sans cette garde, le
    // sous-dossier d'archive ou le fichier passait pour une « plateforme ».
    if (idx + 2 < parts.length &&
        RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')
            .hasMatch(parts[idx + 2].toLowerCase())) {
      return (col, null);
    }
    if (idx + 3 < parts.length) {
      final level3 = parts[idx + 3];
      final ext = (formatExt ?? _pathExt(path)).toLowerCase();
      if (level3.toLowerCase() != ext) plat = level3;
    }
    return (col, plat);
  }

  /// Same as [_onFileReady] but records the play against the album
  /// (updates recent_albums.last_played_at, not track.last_played_at).
  /// Used by all album-queue play paths.
  Future<void> _onFileReadyAsAlbum(
    String path,
    String label, {
    String? artist,
    List<String>? artistNames,
    List<String>? artistIds,
    String? album,
    String? albumId,
    String? formatExt,
    String? onlineId,
    String? artworkUrl,
    String? artworkTargetDir,
    int subsongIdx = 0,
    double? durationS,
    int? subsongCount,
    // Gapless adoption: the native engine already plays this file (see
    // PlayerController.loadFile's adoptHandoff) — metadata only, and the
    // missing-file recovery is moot (the file is being DECODED right now).
    bool adopt = false,
  }) async {
    // The file may simply not be HERE. An account syncs its history and its
    // library between devices, so a row can name a track this device never
    // downloaded - and this path used to hand that path straight to the
    // decoder, which failed with a "format" error for a file it never read.
    //
    // The check lives in THIS funnel rather than in one of its callers: every
    // screen that plays a known file goes through here (library, playlists,
    // recents, search history, an .m3u entry), and putting it upstream would
    // have covered exactly the one screen it was written for. Free for the
    // normal case - a download that just finished leaves the file right there.
    if (!adopt &&
        _recoverMissingFile(
      path:       path,
      label:      label,
      onlineId:   onlineId,
      artist:     artist,
      album:      album,
      albumId:    albumId,
      formatExt:  formatExt,
      artworkUrl: artworkUrl,
      subsongIdx: subsongIdx,
    )) {
      return;
    }
    DownloadCancelToken.current?.throwIfCancelled();
    final loaded = await _controller.loadFile(
      path,
      label,
      subsongIdx:       subsongIdx,
      artist:           artist,
      artistNames:      artistNames,
      artistIds:        artistIds,
      metaAlbum:        album,
      metaAlbumId:      albumId,
      formatExt:        formatExt,
      subsongCount:     subsongCount,
      onlineId:         onlineId,
      source:           onlineId != null ? 'online' : 'local',
      artworkUrl:       artworkUrl,
      artworkTargetDir: artworkTargetDir,
      durationS:        durationS,
      recordAsAlbum:    true,
      adoptHandoff:     adopt,
    );
    if (!loaded && (_carPlay?.playback.busy ?? false)) {
      throw StateError('Unable to decode track');
    }
  }

  static const _kSidExts = {
    'sid',
    'psid',
    'rsid',
    'mus',
    'str',
    'dat',
    'prg',
    'p00'
  };

  /// Like _onFileReady but also clears the queue.
  /// Used when a single local file is opened via the file picker so that
  /// prev/next from a previous album don't linger.
  void _onSingleLocalFileReady(
    String path,
    String label, {
    String? artist,
    List<String>? artistNames,
    List<String>? artistIds,
    String? album,
    String? albumId,
    String? formatExt,
    String? onlineId,
    String? artworkUrl,
    String? artworkTargetDir,
    int subsongIdx = 0,
    double? durationS,
    int? subsongCount,
  }) {
    _exitStation();
    _queue.clear();
    _queueIdx = -1;
    _controller.clearQueue();
    _refreshQueueNav();
    _onFileReady(
      path,
      label,
      artist:           artist,
      artistNames:      artistNames,
      artistIds:        artistIds,
      album:            album,
      albumId:          albumId,
      formatExt:        formatExt,
      onlineId:         onlineId,
      artworkUrl:       artworkUrl,
      artworkTargetDir: artworkTargetDir,
      subsongIdx:       subsongIdx,
      durationS:        durationS,
      subsongCount:     subsongCount,
    );
    final ext = (formatExt ?? _pathExt(path)).toLowerCase();
    if (_kSidExts.contains(ext)) {
      _applyLocalSidMeta(path);
    }
  }


  /// The catalogue row for a file that is NOT on this device, when the
  /// catalogue can still hand it back. Null when nothing identifies it there —
  /// a file that only ever existed on another device, which no download can
  /// recover.
  ///
  /// Everything but the id is derived from the PATH, and each piece is there
  /// for a reason paid at least once:
  ///  * the collection (`…/online/<collection>/…`) scopes the album
  ///    re-resolution, which otherwise matches a homonym in another collection;
  ///  * an album-grain collection files its tracks under
  ///    `…/online/<collection>/<albumId>/…`, and that key IS the album uuid
  ///    when it was known at download time — free, offline, and exactly what
  ///    the re-resolution wants;
  ///  * the QUEUE's album is the last resort, and only for a track that really
  ///    belongs to one (it then carries the album NAME too). `_queueAlbumId`
  ///    outlives the album that set it, and here it does not merely mislabel a
  ///    row: this id DECIDES WHERE THE FILE IS DOWNLOADED.
  /// A play asked for a file that is not on this device: fetch it from the
  /// catalogue and play it, or say plainly that it cannot be fetched. Returns
  /// true when it took over, i.e. when the caller must not go on to load.
  ///
  /// Both outcomes matter. A track can be missing here and perfectly present
  /// elsewhere - an account syncs its history and its library across devices -
  /// and a file that only ever existed on another device is recoverable by
  /// nobody, which is worth saying rather than failing as a format error.
  /// The path a catalogue fetch is currently trying to restore. See the guard
  /// in [_recoverMissingFile].
  String? _recoveringPath;

  bool _recoverMissingFile({
    required String path,
    required String label,
    String? onlineId,
    String? artist,
    String? album,
    String? albumId,
    String? formatExt,
    String? artworkUrl,
    int subsongIdx = 0,
  }) {
    if (LocalRoots.instance.existsHereSync(path)) {
      _recoveringPath = null;
      return false;
    }
    // Re-entrancy guard, and it is not theoretical: the download hands the file
    // back through _onFileReadyAsAlbum, which runs this same check. If the file
    // ever lands somewhere other than the path we were asked for, the two would
    // call each other for ever, downloading each time. One attempt per path.
    if (_recoveringPath == path) {
      _recoveringPath = null;
      if (mounted) {
        AppSnack.show(context, context.l10n.playbackFileMissing(label),
            duration: const Duration(seconds: 4));
      }
      return true;
    }
    final row = _catalogueRowForMissingFile(
      path:       path,
      title:      label,
      onlineId:   onlineId,
      artist:     artist,
      album:      album,
      albumId:    albumId,
      formatExt:  formatExt,
      artworkUrl: artworkUrl,
      subsongIdx: subsongIdx,
    );
    if (row != null) {
      _recoveringPath = path;
      unawaited(downloadAndPlay(context, row, _onFileReadyAsAlbum));
      return true;
    }
    if (mounted) {
      AppSnack.show(context, context.l10n.playbackFileMissing(label),
          duration: const Duration(seconds: 4));
    }
    return true;
  }

  SearchResult? _catalogueRowForMissingFile({
    required String path,
    required String title,
    String? onlineId,
    String? artist,
    String? album,
    String? albumId,
    String? formatExt,
    String? artworkUrl,
    int subsongIdx = 0,
  }) {
    if (onlineId == null || onlineId.isEmpty) return null;
    if (catalogueSongId(onlineId) == null) return null;   // a path, not an id
    final (pathColl, pathPlat) = _albumContextFromPath(path, formatExt);
    final pathFromDisk = () {
      final parts = path.split(p.separator);
      final i = parts.indexOf('online');
      return (i >= 0 && i + 2 < parts.length)
          ? catalogueSongId(parts[i + 2])
          : null;
    }();
    return SearchResult(
      songId:      onlineId,
      collection:  pathColl ?? '',
      title:       title,
      filename:    p.basename(path),
      album:       album,
      albumId: albumId ??
          pathFromDisk ??
          _queueAlbumIdFor(album),
      formatExt:   formatExt ?? _pathExt(path),
      downloadUrl: null,
      fileSize:    0,
      year:        null,
      totalCount:  0,
      artistNames: artist != null ? [artist] : const [],
      platform:    pathPlat,
      artworkUrl:  artworkUrl,
      subsongIdx:  subsongIdx,
    );
  }

  static String _pathExt(String path) {
    final dot = path.lastIndexOf('.');
    return dot >= 0 ? path.substring(dot + 1) : '';
  }

  // ── Queue management ────────────────────────────────────────────────────────

  /// What the sidebar queue panel shows: the real queue, or a one-entry
  /// stand-in for the currently loaded track when a single file is playing
  /// (single-track plays deliberately clear the queue).
  /// Le panneau de file du bureau: la barre latérale de la coquille ET le
  /// panneau à droite du mini lecteur — mêmes gestes, mêmes rappels.
  /// [compact] (mini lecteur, 132 px de haut au plancher): ni titre, ni
  /// aléatoire / répétition (ils sont dans son transport), ni croix (le bouton
  /// de file du transport referme) — l'en-tête tient alors sur UNE ligne et
  /// laisse la hauteur à la liste. Les lignes y sont du texte seul, 20 px
  /// (QueuePanel.dense).
  Widget _queuePanel(BuildContext context,
      {VoidCallback? onClose, bool compact = false}) {
    final cs = Theme.of(context).colorScheme;
    return QueuePanel(
      cs: cs,
      queue: _sidebarQueue(),
      currentIdx: _controller.queue.isEmpty ? 0 : _controller.queueIdx,
      onTap: _controller.goToQueueIndex,
      backgroundColor: Colors.transparent,
      title: compact ? null : context.l10n.playerQueue,
      onClose: compact ? null : onClose,
      shuffleEnabled: _controller.shuffleEnabled,
      onToggleShuffle: compact ? null : _controller.toggleShuffle,
      loopMode: _controller.loopMode,
      onCycleLoop: compact ? null : _controller.cycleLoopMode,
      onAddToPlaylist: _queue.isEmpty
          ? null
          : () => showAddToPlaylistSheet(context,
              resolveTrackIds: _queueTrackIds),
      onClearQueue: _queue.isEmpty ? null : _clearQueue,
      onReorder: _queue.isEmpty ? null : _reorderQueue,
      onRemove: _queue.isEmpty ? null : _removeFromQueue,
      autoplayEnabled: UserSettings.instance.queueAutoplay,
      onToggleAutoplay: _toggleAutoplay,
      // Mini lecteur: lignes texte de 20 px, façon liste de Winamp.
      dense: compact,
    );
  }

  List<QueueEntry> _sidebarQueue() {
    if (_controller.queue.isNotEmpty) return _controller.queue;
    return [
      QueueEntry(
          title: _controller.displayTitle, artist: _controller.currentArtist),
    ];
  }

  /// Maps the live queue to tracks-table ids, in queue order, minting rows
  /// for entries never played yet (same helpers as the playlist picker).
  Future<List<String>> _queueTrackIds() async {
    final ids = <String>[];
    for (final it in List<_QueueItem>.of(_queue)) {
      switch (it) {
        case _OnlineItem(:final result):
          ids.addAll(await trackIdsForResults([result]));
        case _LocalItem(:final track):
          ids.addAll(await trackIdsForRecords([track]));
      }
    }
    return ids;
  }

  /// Pochette et chemin local d'une entrée EN LIGNE, relus dans `tracks` —
  /// clefés par l'uid de l'entrée, et d'AFFICHAGE seulement.
  ///
  /// ⚠️ Une entrée de file ne porte que ce que connaissait l'écran qui l'a
  /// mise en file, et une file RESTAURÉE ne porte que ce que le fichier
  /// `queue_state.json` avait figé — son `artwork_url` est l'url du CATALOGUE,
  /// jamais la pochette réellement posée sur le disque. Résultat mesuré:
  /// après un re-téléchargement, `tracks` pointe le sidecar
  /// « dragon breed.avp.jpg » (que le LECTEUR affiche) tandis que la file garde
  /// une url `files.rewamp.app/artwork/modland/…/cover.png` qui ne répond pas —
  /// d'où des vignettes GÉNÉRIQUES à côté d'un lecteur illustré. Même leçon
  /// que pour les entrées de bibliothèque: **la pochette se relit dans
  /// `tracks`**.
  ///
  /// On ne TOUCHE PAS aux `_QueueItem`: leur identité sert de clé ailleurs
  /// (`identical` dans `_armNext`). L'overlay est une couche d'affichage.
  final Map<int, ({String? artworkUrl, String? localPath})> _queueArt = {};

  /// Remplit [_queueArt] pour les entrées en ligne qui n'ont pas de chemin
  /// local, puis republie la file si quelque chose a bougé.
  ///
  /// Hors du chemin critique: une lecture par entrée sur une base que sqflite
  /// SÉRIALISE, ce n'est pas ce qu'on veut entre le tap et le son.
  Future<void> _resolveQueueArtwork() async {
    final todo = [
      for (final it in List<_QueueItem>.of(_queue))
        if (it is _OnlineItem &&
            it.result.localPath == null &&
            it.result.songId.isNotEmpty &&
            !_queueArt.containsKey(it.uid))
          it,
    ];
    if (todo.isEmpty) return;
    var changed = false;
    for (final it in todo) {
      final r = it.result;
      try {
        final rec = await LocalDb.instance
            .getTrackByOnlineId(r.songId, filename: r.filename);
        final art   = rec?.artworkUrl;
        final local = (rec == null || rec.filePath.isEmpty) ? null : rec.filePath;
        // ⚠️ L'ABSENCE se mémorise aussi. Sans ça une entrée que `tracks` ne
        // connaît pas serait re-interrogée à CHAQUE republication de la file
        // (réordonnancement, retrait, avancement) — sur une base que sqflite
        // sérialise, c'est le genre de requête répétée qui a déjà bloqué la
        // file un jour.
        _queueArt[it.uid] = (artworkUrl: art, localPath: local);
        if (art != null || local != null) changed = true;
      } catch (_) {/* une entrée sans pochette n'est pas une erreur */}
    }
    if (changed && mounted) _syncControllerQueue();
  }

  void _syncControllerQueue() {
    // La relecture des pochettes est déclenchée ICI, à chaque publication de la
    // file: c'est le seul point par lequel TOUTES passent (construction,
    // restauration, réordonnancement, retrait). L'appel est asynchrone et
    // idempotent — il ne regarde que les entrées qu'il n'a pas déjà résolues,
    // donc republier n'entraîne pas de boucle.
    unawaited(_resolveQueueArtwork());
    String fileOf(_QueueItem it) => switch (it) {
      _OnlineItem(:final result) => result.filename,
      _LocalItem(:final track)   => p.basename(track.filePath),
    };
    String? albumOf(_QueueItem it) => switch (it) {
      _OnlineItem(:final result) => result.album,
      _LocalItem(:final track)   => track.metaAlbum,
    };
    // A file appearing on more than one queue entry = several subsongs of ONE
    // module → show the FILE as the context line (which module the subsong is
    // from); otherwise show the album.
    final fileCounts = <String, int>{};
    for (final it in _queue) {
      final f = fileOf(it);
      fileCounts[f] = (fileCounts[f] ?? 0) + 1;
    }
    _controller.setQueue(
      _queue.map((item) {
        final f = fileOf(item);
        final subtitle = (fileCounts[f] ?? 0) > 1 ? f : (albumOf(item) ?? f);
        // Artwork context for the row thumbnail (falls back to the themed
        // per-platform placeholder when nothing resolves).
        final (art, alb, local, plat, fmt) = switch (item) {
          // La ligne `tracks` d'abord quand on l'a relue: elle sait où la
          // pochette a ATTERRI, là où la file ne porte que l'url du catalogue.
          _OnlineItem(:final result) => (
              _queueArt[item.uid]?.artworkUrl ?? result.artworkUrl,
              result.album,
              result.localPath ?? _queueArt[item.uid]?.localPath,
              result.platform,
              result.formatExt,
            ),
          _LocalItem(:final track) => (
              track.artworkUrl,
              track.metaAlbum,
              track.filePath,
              null,
              track.formatExt,
            ),
        };
        return QueueEntry(
          id: item.uid,
          title: item.title,
          artist: item.artist,
          subtitle: subtitle,
          artworkUrl: art,
          album: alb,
          localFilePath: local,
          platformName: plat,
          formatHint: fmt,
          // Ce qui permet de renommer la BONNE entrée quand STIL arrive
          // (updateQueueEntries): une position n'est pas une identité.
          subsongIdx: switch (item) {
            _OnlineItem(:final result) => result.subsongIdx,
            _LocalItem(:final track)   => track.subsongIdx,
          },
          autoplay: item.autoplay,
          radio: item.radio,
          pendingArchive:
              item is _LocalItem && isDeferredArchiveTrack(item.track),
        );
      }).toList(),
      currentIdx: _queueIdx,
    );
    // Every queue mutation funnels through here — the staged gapless track may
    // no longer be the right "next", so recompute (cheap; re-staging the same
    // path is a harmless overwrite, and a stale target gets cleared).
    unawaited(_armNext());
  }

  /// Sous repeat-FILE (loopMode 1), la fin de la file rejoint son début: c'est
  /// déjà ce que le relais gapless met en scène (`_armNext`, « loop queue:
  /// wrap »). La règle vit ICI pour que les trois chemins qui avancent — le
  /// bouton « suivant », `_playNext`, et l'armement — ne puissent pas diverger:
  /// un bouton éteint sur la dernière piste alors que la lecture automatique,
  /// elle, reboucle, est exactement le genre d'écart qu'on paie ensuite.
  ///
  /// Repeat-MORCEAU (loopMode 2) est exclu: là il n'y a pas de « suivant », la
  /// piste ne finit jamais. Et une file d'UNE entrée ne reboucle pas non plus —
  /// même seuil que `_armNext`.
  bool get _queueWrapsAtEnd =>
      _controller.loopMode == 1 && _queue.length > 1;

  void _refreshQueueNav() {
    // Radio never ends: keep "next" live even when the rolling window hasn't
    // been refilled yet (_playNext resolves one on demand in that case).
    final radio = _radioPool.isNotEmpty || _stationLive;
    // Autoplay (∞): « suivant » existe tant que le ∞ est allumé — s'il n'a
    // pas encore rempli, _playNext le fait à la demande, comme pour la radio.
    _controller.setQueueNav(
      next: (radio || _autoplayLive || _queueIdx < _queue.length - 1 ||
              _queueWrapsAtEnd)
          ? _playNext
          : null,
      prev: _queueIdx > 0 ? _playPrev : null,
    );
    // Every queue mutation path (start/add/clear/shuffle/jump) ends here —
    // single choke point for the cross-launch snapshot.
    _persistQueue();
  }

  // ── Queue persistence across launches ──────────────────────────────────────

  /// Snapshot the queue + current index (fire-and-forget JSON write).
  /// Online items keep their full SearchResult; local items only their DB
  /// track id (re-fetched at restore, so metadata stays current).
  ///
  /// GROUPÉE: une rafale de modifications (un geste en enchaîne plusieurs, et
  /// chaque changement de piste passe ici) ne fait qu'UNE écriture, 400 ms
  /// après la dernière. Construire et encoder l'instantané est proportionnel
  /// à la file, sur le fil de l'interface.
  void _persistQueue() {
    _persistQueueTimer?.cancel();
    _persistQueueTimer =
        Timer(const Duration(milliseconds: 400), _persistQueueNow);
  }

  Timer? _persistQueueTimer;

  void _persistQueueNow() {
    _persistQueueTimer?.cancel();
    _persistQueueTimer = null;
    final items = <Map<String, dynamic>>[];
    for (final it in _queue) {
      switch (it) {
        case _OnlineItem(:final result):
          items.add({
            't': 'online', 's': it.seq, 'r': result.toJson(),
            if (it.autoplay) 'a': true,
            if (it.radio) 'ro': true,
          });
        case _LocalItem(:final track):
          // Full record, not just the id: local album/folder queues are
          // synthesized on the fly — only tracks that actually PLAYED have a
          // row in the tracks table, so an id-only snapshot lost every other
          // queue entry at restore.
          items.add({
            't': 'local',
            's': it.seq,
            'id': track.id,
            'm': track.toPersistMap(),
          });
      }
    }
    QueuePersistence.save({'v': 1, 'idx': _queueIdx, 'items': items});
  }

  /// Restore the saved queue at launch and reload the track that was playing —
  /// left PAUSED (restoring state, not blasting audio at startup). Skipped
  /// entirely when the previous session crashed during a track load (see
  /// QueuePersistence — the flag was consumed by init() in main()).
  Future<void> _restoreQueueAtLaunch() async {
    if (QueuePersistence.crashedLastLaunch) {
      // Drop the snapshot too: restoring it later would reload the same track.
      await QueuePersistence.clear();
      return;
    }
    final state = await QueuePersistence.load();
    if (state == null) return;
    final rawItems = state['items'];
    if (rawItems is! List || rawItems.isEmpty) return;
    final items = <_QueueItem>[];
    for (final e in rawItems) {
      if (e is! Map) continue;
      try {
        final m = e.cast<String, dynamic>();
        // The saved ORDER is the shuffled one; `seq` is the proper order the
        // shuffle button restores, so it has to survive the snapshot too —
        // without it a restored queue un-shuffled back into its shuffled
        // order, which reads as the button doing nothing. Absent (snapshot
        // written by an older build) → fall back to the position.
        final seq = (m['s'] as num?)?.toInt() ?? _seq();
        if (m['t'] == 'online' && m['r'] is Map) {
          items.add(_OnlineItem(
              SearchResult.fromJson((m['r'] as Map).cast<String, dynamic>()),
              seq)
            ..autoplay = m['a'] == true
            ..radio = m['ro'] == true);
        } else if (m['t'] == 'local' && m['id'] is String) {
          // Prefer the live DB row (metadata stays current); fall back to the
          // serialized record — synthesized queue entries have no DB row.
          final tr = await LocalDb.instance.getTrackById(m['id'] as String) ??
              (m['m'] is Map
                  ? TrackRecord.fromMap((m['m'] as Map).cast<String, dynamic>())
                  : null);
          if (tr != null) items.add(_LocalItem(tr, seq));
        }
      } catch (err) {
        debugPrint('[queue-persist] item skipped: $err');
      }
    }
    if (items.isEmpty || !mounted) return;
    // A track the user started before the restore finished wins.
    if (_queue.isNotEmpty || _controller.hasFile) return;
    // Anything queued from now on must sort AFTER the restored entries.
    for (final it in items) {
      if (it.seq >= _nextQueueSeq) _nextQueueSeq = it.seq + 1;
    }
    _queue
      ..clear()
      ..addAll(items);
    _prefetchFailed.clear();
    _prefetchDone.clear();
    final rawIdx = (state['idx'] as num?)?.toInt() ?? 0;
    _queueIdx = rawIdx.clamp(0, items.length - 1);
    _syncControllerQueue();
    _refreshQueueNav();
    // Prime the player to DISPLAY the restored current track, PAUSED, WITHOUT
    // touching the native decoder. Playback starts on the first play press
    // (onResumePrimed → _playAt). Auto-playing at launch leaked audio on iOS and
    // brought up the media session, which tripped Android's foreground-service
    // watchdog (ForegroundServiceDidNotStartInTimeException → crash loop).
    unawaited(_primeQueueEntry(_queue[_queueIdx]));
  }

  /// Affiche une entrée de file SANS toucher au décodeur: le lecteur montre la
  /// piste, à l'arrêt, et la première pression sur lecture la charge
  /// (`onResumePrimed` → `_playAt`).
  ///
  /// Deux appelants, pour la même raison: la file restaurée au lancement (jouer
  /// tout seul au démarrage laissait fuir du son sur iOS et réveillait la
  /// session média, ce qui déclenchait le chien de garde de service au premier
  /// plan d'Android) et la SUPPRESSION d'un fichier pendant que la lecture est
  /// en pause — dans les deux cas, personne n'a demandé à entendre quoi que ce
  /// soit.
  Future<void> _primeQueueEntry(_QueueItem cur) async {
    switch (cur) {
      case _OnlineItem(:final result):
        String fp;
        try {
          fp = result.localPath ?? await RewampDb.localPath(result);
        } catch (_) {
          fp = result.filename;
        }
        if (!mounted) return;
        _controller.primeForDisplay(
          filePath:   fp,
          label:      result.displayTitle,
          artist:     result.artistLabel.isEmpty ? null : result.artistLabel,
          artistNames: result.artistNames,
          artistIds:   result.artistIds,
          album:      result.album,
          albumId:    result.albumId,
          onlineId:   result.songId,
          artworkUrl: result.artworkUrl,
          subsongIdx: result.subsongIdx,
          durationS:  result.durationMs != null ? result.durationMs! / 1000.0 : null,
        );
        // Collection/platform for the primed screen (source line + album nav),
        // same on-disk-path preference as _playAt.
        final (col, plat) = _albumContextFromPath(fp, result.formatExt);
        _controller.setAlbumContext(
            collectionSlug: col ?? result.collection,
            platformName:   plat ?? result.platform, year: result.year,
            forPath: fp);
      case _LocalItem(:final track):
        _controller.primeForDisplay(
          filePath:   track.filePath,
          label:      track.displayTitle,
          artist:     track.artist,
          album:      track.metaAlbum,
          albumId:    track.albumId,
          onlineId:   track.onlineId,
          artworkUrl: track.artworkUrl,
          subsongIdx: track.subsongIdx,
          durationS:  track.durationS,
        );
        if (track.source == 'online') {
          final (col, plat) =
              _albumContextFromPath(track.filePath, track.formatExt);
          _controller.setAlbumContext(
              collectionSlug: col, platformName: plat,
              forPath: track.filePath);
        }
    }
  }

  // ── Shuffle ──────────────────────────────────────────────────────────────
  //
  // The queue array itself is physically reordered (no separate play-order
  // indirection) so _queueIdx / _playAt(i) / next/prev-by-index keep working
  // unchanged. Each item's `seq` records its original ("proper") position —
  // set once at creation, never mutated — so turning shuffle off can always
  // restore it exactly, including the internal order of an album's tracks or
  // a multi-subsong file's subsongs (they got consecutive seqs when added).

  void _toggleShuffle() {
    _shuffleEnabled = !_shuffleEnabled;
    UserSettings.instance.transportShuffle = _shuffleEnabled;
    if (_shuffleEnabled) {
      _shuffleQueue();
    } else {
      _unshuffleQueue();
    }
    _controller.setShuffleEnabled(_shuffleEnabled);
    _syncControllerQueue();
    _refreshQueueNav();
  }

  /// Shuffles the queue in place, keeping the currently-playing item at its
  /// own index (so nothing about "now playing" changes, only its neighbours).
  void _shuffleQueue() {
    if (_queue.length < 2) return;
    if (_queueIdx < 0 || _queueIdx >= _queue.length) {
      _queue.shuffle();
      return;
    }
    final current = _queue[_queueIdx];
    final others = [
      for (var i = 0; i < _queue.length; i++)
        if (i != _queueIdx) _queue[i],
    ]..shuffle();
    _queue
      ..clear()
      ..addAll(others.take(_queueIdx))
      ..add(current)
      ..addAll(others.skip(_queueIdx));
  }

  /// Un nouveau TOUR de file en lecture aléatoire REMÉLANGE.
  ///
  /// Le mélange est une PERMUTATION calculée une fois (voir _shuffleQueue), et
  /// c'est le bon modèle pour un tour: chaque morceau passe exactement une
  /// fois. Mais le tour SUIVANT — reboucler la file, ou appuyer sur play sur
  /// une file épuisée — rejouait la même permutation, donc le même ordre
  /// indéfiniment tant qu'on ne rebasculait pas le bouton (demandé le
  /// 2026-09-14; c'est ce que remélangent Spotify et Apple Music).
  ///
  /// ⚠️ Et on ne rouvre pas sur la piste qu'on vient de finir: un tirage
  /// uniforme la remet en tête une fois sur N, et à la frontière d'un tour ça
  /// s'entend comme un morceau qui se répète — le seul endroit où un vrai
  /// hasard a l'air d'un bug. Même garde que le tirage de presets projectM.
  void _reshuffleForNewPass() {
    if (!_shuffleEnabled || _queue.length < 2) return;
    final justPlayed = (_queueIdx >= 0 && _queueIdx < _queue.length)
        ? _queue[_queueIdx]
        : null;
    final shuffled = reshuffledForNewPass(_queue, justPlayed: justPlayed);
    _queue
      ..clear()
      ..addAll(shuffled);
    // L'ORDRE a changé: le miroir du contrôleur et l'état des boutons aussi.
    _syncControllerQueue();
    _refreshQueueNav();
  }

  /// Restores the queue's original insertion order (per-item `seq`).
  void _unshuffleQueue() {
    final current = (_queueIdx >= 0 && _queueIdx < _queue.length)
        ? _queue[_queueIdx]
        : null;
    _queue.sort((a, b) => a.seq.compareTo(b.seq));
    if (current != null) _queueIdx = _queue.indexOf(current);
  }

  // ── Endless radio ──────────────────────────────────────────────────────────

  /// Start (or restart) an endless station over [pool]. Seeds the queue with a
  /// single resolved track, plays it, then lets the rolling refill fill ahead.
  Future<void> _startFeaturedRadio(List<FeaturedSlot> pool) async {
    if (pool.isEmpty) return;
    _exitStation();
    _radioPool = List.of(pool);
    _radioResolving = false;
    final first = await _radioResolveOne();
    if (!mounted || _radioPool.isEmpty) return;
    if (first == null) {
      _radioPool = const [];
      AppSnack.show(context, context.l10n.homeAlbumLoadFailed);
      return;
    }
    _queue
      ..clear()
      ..add(_OnlineItem(first, _seq())..radio = true);
    _prefetchFailed.clear();
    _prefetchDone.clear();
    _queueIdx = 0;
    _consecutiveDlFailures = 0;
    _consecutiveLoadFailures = 0;
    _syncControllerQueue();
    _refreshQueueNav();
    await _playAt(0);              // (also kicks off the first _radioRefill)
  }

  /// Leave radio mode (any explicit new play / queue edit). The queue that was
  /// built stays as a normal finite queue.
  void _exitRadio() {
    if (_radioPool.isEmpty) return;
    _radioPool = const [];
    _refreshQueueNav();           // drop the forced-live "next"
  }

  /// Resolve ONE random, directly-playable track from the pool. Picks a random
  /// entry, extracts it if it's a container album (ensureAlbumExtracted is a
  /// no-op for loose-file albums), and returns one random track from it. Tries
  /// a few entries before giving up so one dead album doesn't stall the station.
  Future<SearchResult?> _radioResolveOne() async {
    for (var attempt = 0; attempt < 5 && _radioPool.isNotEmpty; attempt++) {
      final s = _radioPool[_rand.nextInt(_radioPool.length)];
      try {
        List<SearchResult> rows;
        switch (s.kind) {
          case 'album':
            rows = await RewampDb.ensureAlbumExtracted(
                await RewampDb.albumTracks(albumId: s.id, sortBy: 'position'));
          case 'playlist':
            rows = await RewampDb.playlistTracks(s.id);
          default:
            continue;
        }
        if (rows.isEmpty) continue;
        // Une piste de l'album au hasard — et si c'est un fichier à
        // sous-chansons, UNE de ses entrées, pas la première.
        final row = rows[_rand.nextInt(rows.length)];
        final subs = await _subsongEntries(row, eager: false);
        return subs.isEmpty ? row : _radioEntryOf(subs);
      } catch (_) {
        // network / extraction failure on this entry — try another
      }
    }
    return null;
  }

  /// Keep the rolling window filled to [_radioAhead] tracks ahead of the
  /// current one and trimmed to [_radioBehind] behind. One in flight at a time;
  /// re-checked on every advance so it self-corrects if the user outran it.
  Future<void> _radioRefill() async {
    if (_radioResolving) return;
    _radioResolving = true;
    try {
      while (_radioPool.isNotEmpty &&
             (_queue.length - 1 - _queueIdx) < _radioAhead) {
        final r = await _radioResolveOne();
        if (r == null || _radioPool.isEmpty) break;
        _queue.add(_OnlineItem(r, _seq())..radio = true);
        _trimRadioBehind();
        _syncControllerQueue();
        _refreshQueueNav();
      }
    } finally {
      _radioResolving = false;
    }
  }

  /// Drop the oldest entries once more than [_radioBehind] sit behind current,
  /// keeping the current track playing (index shifts, playback untouched).
  void _trimRadioBehind() {
    while (_queueIdx > _radioBehind) {
      _queue.removeAt(0);
      _queueIdx--;
    }
  }

  // ── Radio d'une liste ─────────────────────────────────────────────────────

  /// Démarre une station: un seul morceau dans la file, joué; la fenêtre se
  /// remplit ensuite à chaque avance (_maybeFillStation, depuis _playAt).
  /// [first] = le premier lot du serveur, qui devient le tampon.
  Future<void> _startStation(BuildContext ctx, List<Object> first,
      Future<List<Object>> Function() next) async {
    _exitRadio();
    _exitStation();
    _station = next;
    _stationBuffer.addAll(first);
    _QueueItem? item;
    while (item == null && _stationBuffer.isNotEmpty) {
      item = await _stationItemOf(_stationBuffer.removeAt(0));
      if (!mounted || !identical(_station, next)) return;  // autre lancement
    }
    if (item == null) {
      _exitStation();
      return;
    }
    _playingContainer = null;
    _queue
      ..clear()
      ..add(item);
    _prefetchFailed.clear();
    _prefetchDone.clear();
    _queueIdx = 0;
    _consecutiveDlFailures = 0;
    _consecutiveLoadFailures = 0;
    _syncControllerQueue();
    _refreshQueueNav();
    await _playAt(0);              // (lance aussi le premier remplissage)
  }

  /// Quitte la station: la file construite reste, finie.
  void _exitStation() {
    _stationBuffer.clear();
    if (_station == null) return;
    _station = null;
    _stationDrySignature = null;
    _refreshQueueNav();
  }

  /// Repeat-file boucle sur la file: elle ne finit pas, rien à remplir.
  bool get _stationLive =>
      _station != null && _queue.isNotEmpty && _controller.loopMode != 1;

  /// Radio du navigateur de fichiers locaux (dossier lié, imports,
  /// téléchargements, onglet local de la recherche): une STATION comme les
  /// autres — quelques entrées dans la file, complétées en avançant, un
  /// historique borné. Elle mettait TOUT le dossier dans la file (retour
  /// auteur du 2026-12-12). Les chemins sont tirés par [DeckStation] (chaque
  /// fichier, chaque archive une fois par tour), et ne sont lus qu'au moment
  /// d'entrer dans la file (_localStationItemOf).
  /// 📻 sur les pistes d'une ou de plusieurs playlists (voir
  /// globalStartItemsStation): chaque piste est sa propre entité.
  Future<void> _startItemsStation(BuildContext ctx, List<Object> items) async {
    if (items.isEmpty || !mounted) return;
    final deck = DeckStation<Object, Object>(items, (x) async => [x]);
    final first = await deck.next();
    if (first.isEmpty || !mounted || !ctx.mounted) return;
    await _startStation(ctx, first, deck.next);
  }

  Future<void> _startLocalStation(List<String> pathsIn) async {
    final paths = <String>{
      for (final x in pathsIn)
        if (!isFmBankFileName(x)) x,
    }.toList();
    if (paths.isEmpty || !mounted) return;
    final deck = DeckStation<String, String>(paths, (x) async => [x]);
    final first = await deck.next();
    if (first.isEmpty || !mounted) return;
    await _startStation(context, first, deck.next);
  }

  /// L'entrée de file d'un chemin de la radio locale: UNE piste du fichier
  /// (ou de l'archive), tirée hors des trop courtes. Une archive entre
  /// DIFFÉRÉE, comme dans un lot: dépliée à son tour, réduite à une piste
  /// parce que l'entrée est marquée radio (_expandDeferredArchive). Ce qui
  /// n'est pas jouable (compagnon, pochette) ne donne rien.
  Future<_LocalItem?> _localStationItemOf(String path) async {
    try {
      if (isLocalArchivePath(path)) {
        return _LocalItem(deferredArchiveTrack(path), _seq())..radio = true;
      }
      final paths = await LocalRoots.instance.materialize([path]);
      if (paths.isEmpty || !mounted) return null;
      final tracks = await tracksForLocalPaths(paths,
          controller: _controller, filterCandidates: true);
      if (tracks.isEmpty) return null;
      final one = pickOnePerSource(tracks,
          sourceKey: _localSourceKey, minMs: minSubsongMs, random: _rand);
      if (one.isEmpty) return null;
      return _LocalItem(one.first, _seq())..radio = true;
    } catch (e) {
      debugPrint('[station] $path: $e');
      return null;
    }
  }

  /// UNE entrée par morceau: un fichier à sous-chansons ou un album entre par
  /// une de ses entrées, tirée AU HASARD hors des trop courtes
  /// (pickRadioEntry; dépliage sans téléchargement, `eager: false`). Un UADE
  /// dont le serveur ne connaît pas la liste reste DIFFÉRÉ: le tirage se fait
  /// quand il se déplie, à son tour (_playAt).
  Future<_QueueItem?> _stationItemOf(Object o) async {
    if (o is String) return _localStationItemOf(o);
    // Une entrée de playlist: elle désigne déjà UNE piste (sous-chanson
    // comprise), et une entrée pas encore téléchargée porte son id de
    // catalogue — _playAt la télécharge à son tour, comme « Tout lire ».
    if (o is TrackRecord) return _LocalItem(o, _seq())..radio = true;
    final r = o as SearchResult;
    try {
      final subs = await _subsongEntries(r, eager: false);
      if (subs.isEmpty) return null;
      final first = _radioEntryOf(subs);
      final deferred = subs.length == 1 &&
          UadeInfoService.isUadePath(first.filename) &&
          !_isResolvedSubsong(first);
      return _OnlineItem(first, _seq(), deferExpand: deferred)..radio = true;
    } catch (_) {
      return null;
    }
  }

  /// L'entrée qu'une radio retient parmi [subs] (voir pickRadioEntry).
  SearchResult _radioEntryOf(List<SearchResult> subs) => pickRadioEntry(subs,
      durationMs: (x) => x.durationMs, minMs: minSubsongMs, random: _rand);

  /// Garde au plus [_radioBehind] entrées derrière la piste en cours.
  void _trimStationBehind() {
    if (_queueIdx <= _radioBehind) return;
    while (_queueIdx > _radioBehind) {
      _queue.removeAt(0);
      _queueIdx--;
    }
    _syncControllerQueue();
    _refreshQueueNav();
  }

  /// Tient la fenêtre: élague derrière, puis complète jusqu'à [_radioAhead]
  /// entrées devant, depuis le tampon (rechargé par la station quand il est
  /// vide). Un remplissage à la fois; abandonné si la station a été quittée.
  Future<void> _maybeFillStation({bool force = false}) async {
    final station = _station;
    if (station == null || !_stationLive || _queueIdx < 0) return;
    _trimStationBehind();
    int ahead() => _queue.length - 1 - _queueIdx;
    if (ahead() >= _radioAhead || _stationFilling) return;
    final sig = _autoplayTailSignature();
    if (!force && sig == _stationDrySignature) return;
    _stationFilling = true;
    try {
      var added = 0;
      var reloads = 0;
      while (ahead() < _radioAhead) {
        if (_stationBuffer.isEmpty) {
          // Borné: une portée dont aucun morceau ne se déplie ne doit pas
          // faire tourner la boucle sans fin.
          if (++reloads > 2) break;
          final rows = await station();
          if (!mounted || !identical(_station, station)) return;
          if (rows.isEmpty) break;
          _stationBuffer.addAll(rows);
        }
        final item = await _stationItemOf(_stationBuffer.removeAt(0));
        if (!mounted || !identical(_station, station)) return;
        if (item == null) continue;
        _queue.add(item);
        added++;
        _syncControllerQueue();
        _refreshQueueNav();
      }
      if (added == 0) {
        _stationDrySignature = sig;
        return;
      }
      _stationDrySignature = null;
      _controller.queueExhausted = false;
      debugPrint('[station] +$added, ${_stationBuffer.length} en réserve');
      _prefetchNextDownload();
    } catch (e) {
      debugPrint('[station] échec: $e');
    } finally {
      _stationFilling = false;
    }
  }

  // ── Autoplay (∞) ──────────────────────────────────────────────────────────
  //
  // Quand la file touche à sa fin, des morceaux proches de ce qui vient de
  // jouer y sont ajoutés (autoplay.dart décide lesquels, à sec). Pas un mode
  // comme la radio — une propriété de la FIN de toute file, qu'on ne quitte
  // pas en jouant autre chose. Repeat-file est exclu: la file ne finit pas.

  bool _autoplayFilling = false;

  /// La fin de file qui n'a RIEN donné (hors ligne, artiste inconnu du
  /// serveur): on ne redemande pas à chaque tick, seulement quand la file a
  /// changé ou sur un geste explicite (`force`).
  String? _autoplayDrySignature;

  /// Le dernier état du réglage vu par la coquille, pour n'agir qu'au
  /// BASCULEMENT (Réglages → Lecture change la valeur sans passer par le ∞).
  bool _autoplayWasOn = UserSettings.instance.queueAutoplay;

  bool get _autoplayLive =>
      UserSettings.instance.queueAutoplay &&
      _radioPool.isEmpty &&
      _station == null &&
      _queue.isNotEmpty &&
      _controller.loopMode != 1;

  String _autoplayTailSignature() =>
      _queue.isEmpty ? '' : '${_queue.last.uid}:${_queue.length}';

  /// L'index de la première entrée du ∞ APRÈS la piste en cours — là où un
  /// ajout manuel « à la fin » s'insère. Fin de file s'il n'y en a pas.
  int _autoplayTailStart() {
    for (var i = _queueIdx + 1; i < _queue.length; i++) {
      if (_queue[i].autoplay) return i;
    }
    return _queue.length;
  }

  /// Les graines: la FIN de la file (ce qui aura joué juste avant que le ∞
  /// prenne la main), la plus récente d'abord — puis, en mode automatique,
  /// quelques artistes de l'HISTORIQUE que la file ne porte pas déjà. Une
  /// file d'un seul artiste sans groupe ne nourrit sinon que lui, et comme
  /// les graines suivantes sont la fin de la file, on n'en sortait plus.
  Future<List<AutoplaySeed>> _autoplayQueueSeeds() async {
    const n = 5;
    final tail = _queue.sublist(math.max(0, _queue.length - n)).reversed;
    final seeds = [for (final it in tail) _autoplaySeedOf(it)];
    final known = <String>{
      for (final s in seeds)
        for (final a in s.artistNames) a.toLowerCase(),
    };
    var extra = 0;
    for (final s in await _autoplayHistorySeeds()) {
      if (extra >= 3) break;
      if (known.contains(s.artistNames.single.toLowerCase())) continue;
      seeds.add(s);
      extra++;
    }
    return seeds;
  }

  AutoplaySeed _autoplaySeedOf(_QueueItem it) => switch (it) {
        _OnlineItem(:final result) => AutoplaySeed(
            artistIds: result.artistIds,
            artistNames: result.artistNames,
            collection: result.collection,
            platform: result.platform),
        _LocalItem(:final track) => AutoplaySeed(
            artistNames: [if ((track.artist ?? '').isNotEmpty) track.artist!],
            collection: track.collectionSlug,
            platform: track.platformName),
      };

  /// Mode « écoutes récentes »: les graines viennent de l'historique, un
  /// artiste par graine, sans doublon.
  Future<List<AutoplaySeed>> _autoplayHistorySeeds() async {
    final recent = await LocalDb.instance.getRecentTracks(limit: 30);
    final seen = <String>{};
    final out = <AutoplaySeed>[];
    for (final t in recent) {
      final a = (t.artist ?? '').trim();
      if (a.isEmpty || !seen.add(a.toLowerCase())) continue;
      out.add(AutoplaySeed(
          artistNames: [a],
          collection: t.collectionSlug,
          platform: t.platformName));
      if (out.length >= 5) break;
    }
    return out;
  }

  String? _autoplayIdOf(_QueueItem it) => switch (it) {
        _OnlineItem(:final result) => AutoplayPlanner.fileIdOf(result.songId),
        _LocalItem(:final track) => track.onlineId,
      };

  /// Les vraies sources, branchées sur le catalogue. `random` avec une graine
  /// tirée ici: deux remplissages ne rendent pas la même page.
  Future<List<SearchResult>> _autoplayFetch(AutoplayQuery q) {
    final seed = _rand.nextInt(1 << 30).toString();
    return switch (q.source) {
      AutoplaySource.artist => RewampDb.browse(
          artistId: q.artistId,
          artistName: q.artistId == null ? q.artistName : null,
          sortBy: 'random', seed: seed, limit: q.limit),
      AutoplaySource.group => RewampDb.browse(
          tags: [q.groupName!], tagCategories: const ['group'],
          sortBy: 'random', seed: seed, limit: q.limit),
      AutoplaySource.collection => RewampDb.browse(
          collection: q.collection, platform: q.platform,
          sortBy: 'random', seed: seed, limit: q.limit),
    };
  }

  Future<List<String>> _autoplayGroupsOf(String? id, String? name) async {
    if ((name ?? '').isEmpty && id == null) return const [];
    final d = await RewampDb.getArtistDetails(name ?? '', artistId: id);
    return d?.groups ?? const [];
  }

  /// Remplit si la piste en cours est l'avant-dernière ou la dernière. Un
  /// remplissage à la fois; la file est RELUE après les attentes, et un plan
  /// qui ne correspond plus à la file qu'il a vue est jeté.
  Future<void> _maybeFillAutoplay({bool force = false}) async {
    if (!_autoplayLive || _queueIdx < 0) return;
    if (!force && _queue.length - 1 - _queueIdx > 1) return;
    if (_autoplayFilling) return;
    final sig = _autoplayTailSignature();
    if (!force && sig == _autoplayDrySignature) return;
    _autoplayFilling = true;
    try {
      final s = UserSettings.instance;
      final mode = s.queueAutoplayMode;
      final seeds = mode == AutoplayMode.recent
          ? await _autoplayHistorySeeds()
          : await _autoplayQueueSeeds();
      // Ni ce qui est dans la file, ni ce qu'on vient d'entendre.
      final exclude = <String>{
        for (final it in _queue)
          if (_autoplayIdOf(it) case final id? when id.isNotEmpty) id,
        for (final t in await LocalDb.instance.getRecentTracks(limit: 100))
          if (t.onlineId case final id? when id.isNotEmpty) id,
      };
      final rows = await AutoplayPlanner(
        fetch: _autoplayFetch,
        groupsOf: _autoplayGroupsOf,
        rand: _rand,
      ).plan(mode: mode, seeds: seeds, exclude: exclude,
          size: s.queueAutoplaySize);
      if (!mounted || !_autoplayLive) return;
      if (sig != _autoplayTailSignature()) return;   // la file a bougé: au tour suivant
      if (rows.isEmpty) {
        _autoplayDrySignature = sig;
        return;
      }
      // Un fichier à sous-chansons COMPTE pour un morceau: déplié par le même
      // chemin que la file d'album (sans téléchargement: `eager: false`),
      // tourné sur son sous-chant de DÉPART, et seul celui-là entre. Un UADE
      // dont le serveur ne connaît pas la liste reste une entrée DIFFÉRÉE,
      // dépliée quand on l'atteint (_playAt), comme ailleurs.
      final items = await _autoplayItemsOf(rows);
      if (!mounted || sig != _autoplayTailSignature()) return;
      if (items.isEmpty) {
        _autoplayDrySignature = sig;
        return;
      }
      _autoplayDrySignature = null;
      _queue.addAll(items);
      _controller.queueExhausted = false;
      _syncControllerQueue();
      _refreshQueueNav();
      debugPrint('[autoplay] +${items.length} (${mode.name}) après '
          '${_queue.length - items.length} entrées');
      _prefetchNextDownload();
    } catch (e) {
      debugPrint('[autoplay] échec: $e');
    } finally {
      _autoplayFilling = false;
    }
  }

  /// Les lignes du planificateur en entrées de file (voir _maybeFillAutoplay).
  /// [mark] = faux quand elles FONDENT la file (mode veille sur file vide): ce
  /// n'est pas une suite que couper le ∞ devrait retirer.
  Future<List<_OnlineItem>> _autoplayItemsOf(List<SearchResult> rows,
      {bool mark = true}) async {
    final items = <_OnlineItem>[];
    for (final r in rows) {
      final subs = _rotateToTopEntry(r, await _subsongEntries(r, eager: false));
      if (subs.isEmpty) continue;
      final first = subs.first;
      final deferred = subs.length == 1 &&
          UadeInfoService.isUadePath(first.filename) &&
          !_isResolvedSubsong(first);
      items.add(_OnlineItem(first, _seq(), deferExpand: deferred)
        ..autoplay = mark);
    }
    return items;
  }

  /// Le ∞ du panneau de file: le MÊME réglage que Réglages → Lecture. Les
  /// effets de bord (vider la suite, remplir) vivent dans le listener du
  /// réglage, pour que les deux entrées fassent exactement pareil.
  void _toggleAutoplay() {
    UserSettings.instance.queueAutoplay = !UserSettings.instance.queueAutoplay;
  }

  /// Coupé: ce que le ∞ avait mis APRÈS la piste en cours s'en va — ce qui a
  /// joué reste (c'est de l'historique). Allumé: on remplit si la fin est
  /// proche. Dans les deux cas le bouton « suivant » suit.
  void _onAutoplaySettingChanged() {
    final on = UserSettings.instance.queueAutoplay;
    if (on == _autoplayWasOn) return;
    _autoplayWasOn = on;
    _autoplayDrySignature = null;
    if (!on) {
      final drop = <int>{
        for (var i = _queueIdx + 1; i < _queue.length; i++)
          if (_queue[i].autoplay) i,
      };
      if (drop.isNotEmpty) _removeFromQueue(drop);
    }
    _refreshQueueNav();
    if (on) {
      final run = _maybeFillAutoplay();
      _autoplayKick = run;
      unawaited(run);
    }
  }

  /// Le remplissage lancé par le dernier ALLUMAGE du ∞: le mode veille
  /// l'attend quand la file était finie, pour jouer la suite plutôt que de
  /// relancer la file depuis son début.
  Future<void>? _autoplayKick;

  // ── Mode veille (sleep_timer.dart) ────────────────────────────────────────
  // La minuterie ne touche ni à la file ni au moteur: elle demande ici. Les
  // chemins de lecture restent ceux de la coquille et du contrôleur.

  void _wireSleepTimer() {
    SleepTimer.instance
      ..onGain = ((g) => _controller.sleepGain = g)
      ..onStart = _onSleepTimerStart
      ..onExpire = _onSleepTimerExpired;
  }

  void _unwireSleepTimer() {
    SleepTimer.instance
      ..onGain = null
      ..onStart = null
      ..onExpire = null
      ..cancel();
  }

  /// À l'armement: une file qui finirait avant la minuterie se prolonge par
  /// le ∞, une file VIDE part des écoutes récentes, et la lecture démarre.
  Future<void> _onSleepTimerStart() async {
    final action = sleepStartAction(
      queueLength: _queue.length,
      currentIndex: _queueIdx,
      loopMode: _controller.loopMode,
      radioActive: _radioPool.isNotEmpty || _station != null,
      autoplayOn: UserSettings.instance.queueAutoplay,
      isPlaying: _controller.isPlaying,
    );
    switch (action) {
      case SleepStartAction.startFromRecent:
        // ∞ d'abord (le listener ne fait rien sur une file vide): la file
        // posée ensuite se prolongera seule.
        UserSettings.instance.queueAutoplay = true;
        await _startSleepFromRecent();
        return;
      case SleepStartAction.enableAutoplay:
        // Le listener du réglage remplit (_onAutoplaySettingChanged).
        UserSettings.instance.queueAutoplay = true;
      case SleepStartAction.none:
        break;
    }
    if (!mounted || _controller.isPlaying) return;
    // File finie: « lecture » la relancerait depuis son DÉBUT. Le ∞ vient de
    // s'allumer — on attend sa suite et on la joue.
    if (_controller.queueExhausted && action == SleepStartAction.enableAutoplay) {
      try { await _autoplayKick; } catch (_) {}
      if (!mounted) return;
      if (_queueIdx + 1 < _queue.length) {
        await _playAt(_queueIdx + 1);
        return;
      }
    }
    if (_controller.isPlaying) return;
    // Même geste que le bouton lecture: reprise, file restaurée non chargée
    // (primed), file finie — tout passe par lui.
    _controller.togglePlay();
  }

  /// File vide: les dernières écoutes encore SUR LE DISQUE, une par fichier,
  /// mélangées; à défaut (rien d'ici, ou tout purgé) le planificateur du ∞ en
  /// mode « récents », qui part des artistes de l'historique.
  Future<void> _startSleepFromRecent() async {
    final recent = await LocalDb.instance.getRecentTracks(limit: 60);
    final byFile = <String, TrackRecord>{};
    for (final t in recent) {
      byFile.putIfAbsent(t.filePath, () => t);
      if (byFile.length >= 20) break;
    }
    final present = await presentPaths(byFile.keys);
    final picks = [
      for (final t in byFile.values)
        if (present.contains(t.filePath)) t,
    ].take(10).toList()
      ..shuffle(_rand);
    if (!mounted) return;
    if (picks.isNotEmpty) {
      await _startLocalTrackQueue(context, picks);
      return;
    }
    List<_OnlineItem> items = const [];
    try {
      final seeds = await _autoplayHistorySeeds();
      final rows = await AutoplayPlanner(
        fetch: _autoplayFetch,
        groupsOf: _autoplayGroupsOf,
        rand: _rand,
      ).plan(
          mode: AutoplayMode.recent,
          seeds: seeds,
          exclude: const {},
          size: UserSettings.instance.queueAutoplaySize);
      items = await _autoplayItemsOf(rows, mark: false);
    } catch (e) {
      debugPrint('[sleep] départ depuis les récents: $e');
    }
    if (!mounted) return;
    // Entre-temps l'utilisateur a pu lancer autre chose: on ne l'écrase pas.
    if (_queue.isNotEmpty || _controller.isPlaying) return;
    if (items.isEmpty) {
      AppSnack.show(context, context.l10n.sleepTimerNothingToPlay);
      return;
    }
    _exitRadio();
    _exitStation();
    _playingContainer = null;
    _queue
      ..clear()
      ..addAll(items);
    _prefetchFailed.clear();
    _prefetchDone.clear();
    _queueIdx = 0;
    _consecutiveDlFailures = 0;
    _consecutiveLoadFailures = 0;
    _syncControllerQueue();
    _refreshQueueNav();
    await _playAt(0);
  }

  void _onSleepTimerExpired() {
    // Le geste du bouton pause (chargement en vol compris: togglePlay ne
    // décide alors que du démarrage de la piste qui arrive).
    if (_controller.isPlaying) _controller.togglePlay();
    if (mounted) {
      AppSnack.show(context, context.l10n.sleepTimerEnded,
          duration: const Duration(seconds: 5));
    }
  }

  // ── Manual queue editing (reorder / remove) ────────────────────────────────
  //
  // The queue is a PLAIN LIST and _queueIdx is a position in it, so every edit
  // has to keep that index pointing at the same track — the alternative (an
  // identity lookup) does not exist here: the same file legitimately appears
  // several times (subsongs, a track queued twice).

  /// [newIndex] is the FINAL position, already adjusted for the item having
  /// left [oldIndex] — that is what ReorderableListView's onReorderItem gives
  /// (its deprecated onReorder made every caller subtract one by hand).
  void _reorderQueue(int oldIndex, int newIndex) {
    if (oldIndex == newIndex ||
        oldIndex < 0 || oldIndex >= _queue.length ||
        newIndex < 0 || newIndex >= _queue.length) {
      return;
    }
    setState(() {
      final item = _queue.removeAt(oldIndex);
      _queue.insert(newIndex, item);
      if (_queueIdx == oldIndex) {
        _queueIdx = newIndex;
      } else {
        if (oldIndex < _queueIdx) _queueIdx--;
        if (newIndex <= _queueIdx) _queueIdx++;
      }
      // The arrangement the user just made IS the queue order now — see the
      // note on _QueueItem.seq: without this, turning shuffle off would re-sort
      // by the original order and undo it.
      for (int i = 0; i < _queue.length; i++) {
        _queue[i].seq = i;
      }
    });
    _syncControllerQueue();
    _refreshQueueNav();
  }

  void _removeFromQueue(Set<int> indices) {
    if (indices.isEmpty || _queue.isEmpty) return;
    final removedCurrent = indices.contains(_queueIdx);
    final removedBefore = indices.where((i) => i < _queueIdx).length;
    // Where the next surviving track lands — out of range when the removal
    // took everything after the current one too.
    final nextIdx = _queueIdx - removedBefore;

    setState(() {
      final kept = <_QueueItem>[];
      for (int i = 0; i < _queue.length; i++) {
        if (!indices.contains(i)) kept.add(_queue[i]);
      }
      _queue
        ..clear()
        ..addAll(kept);
      _queueIdx = _queue.isEmpty
          ? -1
          : (_queueIdx - removedBefore).clamp(0, _queue.length - 1);
    });
    _syncControllerQueue();
    _refreshQueueNav();

    if (!removedCurrent) return;
    // The track that was playing has just left the queue: hand over to the one
    // that shifted into its slot, or fold the player away when there is none.
    if (nextIdx >= 0 && nextIdx < _queue.length) {
      _playAt(nextIdx);
    } else {
      _controller.stopAndTearDown();
    }
  }

  /// Vide la file ET arrête ce qui joue. Les deux vont ensemble: laisser le
  /// morceau en cours ne vide pas la file, ça la vide de tout SAUF de ce qu'on
  /// entend — et la piste restante n'aurait plus ni suivante ni précédente.
  ///
  /// `_exitRadio()` d'abord, sinon la station remplit à nouveau la file dans la
  /// foulée et le geste n'a l'air de rien faire.
  void _clearQueue() {
    _exitRadio();
    _exitStation();
    setState(() {
      _queue.clear();
      _queueIdx = -1;
      _controller.queueExhausted = false;
    });
    _syncControllerQueue();
    _refreshQueueNav();
    _controller.stopAndTearDown();
  }

  Future<void> _playNext() async {
    // Radio: the rolling refill usually keeps a few tracks ahead, but if the
    // user (or auto-advance) outran it, resolve one right now so the station
    // never dead-ends.
    if (_radioPool.isNotEmpty && _queueIdx + 1 >= _queue.length) {
      final r = await _radioResolveOne();
      if (_radioPool.isEmpty) return;       // radio exited during the resolve
      if (r != null) {
        _queue.add(_OnlineItem(r, _seq())..radio = true);
        _syncControllerQueue();
        _refreshQueueNav();
      }
    }
    // Station: même filet que le ∞ — le remplissage anticipé a pu manquer.
    if (_stationLive && _queueIdx + 1 >= _queue.length) {
      await _maybeFillStation(force: true);
    }
    if (_queueIdx + 1 < _queue.length) return _playAt(_queueIdx + 1);
    // Dernière piste sous repeat-file: on repart de la première.
    if (_queueWrapsAtEnd) return _playAt(0);
    // Autoplay (∞): le remplissage anticipé a pu manquer (hors ligne, source
    // muette) — on le retente ICI, et l'on avance si quelque chose est venu.
    if (_autoplayLive) {
      await _maybeFillAutoplay(force: true);
      if (_queueIdx + 1 < _queue.length) return _playAt(_queueIdx + 1);
      // Rien n'est venu (hors ligne, rien de proche): la file est finie
      // comme sans ∞ — le prochain « lecture » repart du début.
      _controller.queueExhausted = true;
    }
  }

  Future<void> _downloadAndPlayOnline(BuildContext ctx, SearchResult r) async {
    _exitRadio();
    _exitStation();
    _playingContainer = RewampDb.isContainerRow(r)
        ? (r.subsongIdx != 0 ? r.withSubsong(0) : r)
        : null;
    await downloadAndPlay(ctx, r, _onFileReadyAsAlbum);
    // downloadToLibrary returns instantly here (file just downloaded); use the
    // path to recover the platform, which server browse may not provide. If the
    // download failed, downloadAndPlay already surfaced the error — skip.
    // Archive-based tracks (RSN subsong: no per-track downloadUrl) can't go
    // through downloadToLibrary at all — it throws and flashes a spurious
    // "Téléchargement impossible" banner; resolve the path from the DB instead.
    try {
      final path = (r.downloadUrl != null)
          ? await RewampDb.downloadToLibrary(r)
          : ((await LocalDb.instance
                  .getTrackByOnlineId(r.songId, filename: r.filename))
              ?.filePath);
      if (path == null) return;
      final (col, plat) = _albumContextFromPath(path, r.formatExt);
      _controller.setAlbumContext(
          collectionSlug: col ?? r.collection, platformName: plat ?? r.platform,
          year: r.year, forPath: path);
    } catch (_) {}
  }
  Future<void> _playPrev() => _playAt(_queueIdx - 1);

  /// Restores the queue counter/highlight to [idx] (the track actually playing)
  /// after a failed jump left it on an unplayable entry. No-op when nothing is
  /// playing (nothing to stay on) or [idx] is out of range.
  void _restoreQueueIdx(int idx) {
    if (idx < 0 || idx >= _queue.length || !_controller.hasFile) return;
    _queueIdx = idx;
    _controller.updateQueueIdx(idx);
    _refreshQueueNav();
  }

  /// Plays queue entry [i]. [revertTo] is the index to fall back to if the whole
  /// attempt fails (no retry, no advance) — so a manual jump to an UNPLAYABLE
  /// track doesn't leave the player's counter/highlight stranded on it while the
  /// audio (and title/artwork) stay on the track that's actually still playing.
  /// Threaded through the auto-advance chain so a run of failures restores to the
  /// track that was playing BEFORE the jump, not an intermediate skipped one.
  /// A resolved ONLINE queue entry is ready on disk: hand it to the player and
  /// apply its context. Shared by _playAt and the gapless adoption thunk —
  /// [adopt] runs the metadata half only (the native engine already plays it).
  void _playResolvedOnline(SearchResult result, String path, int subsongIdx,
      String? artworkDir, {bool adopt = false}) {
    _onFileReadyAsAlbum(
      path,
      result.displayTitle,
      artist:           result.artistLabel.isEmpty ? null : result.artistLabel,
      artistNames:      result.artistNames,
      artistIds:        result.artistIds,
      album:            result.album,
      albumId:          result.albumId,
      formatExt:        result.formatExt,
      onlineId:         result.songId,
      artworkUrl:       result.artworkUrl,
      artworkTargetDir: artworkDir,
      subsongIdx:       subsongIdx,
      durationS:        result.durationMs != null ? result.durationMs! / 1000.0 : null,
      subsongCount:     result.subsongCount,
      adopt:            adopt,
    );
    // STIL info (get_sid_info) for the ⓘ panel — was only wired for
    // locally-replayed SID files (_LocalItem below); an online SID
    // played here for the first time never got it fetched/cached.
    if (_kSidExts.contains(result.formatExt.toLowerCase())) {
      _applyLocalSidMeta(path);
    }
    // Prefer the on-disk path for platform: server browse often returns a
    // null platform per track (jw_psf), so result.platform is unreliable.
    final (col, plat) = _albumContextFromPath(path, result.formatExt);
    _controller.setAlbumContext(
        collectionSlug: col ?? result.collection,
        platformName:   plat ?? result.platform, year: result.year,
        forPath: path);
  }

  /// Same for a LOCAL queue entry whose file exists.
  Future<void> _playResolvedLocal(TrackRecord track, {bool adopt = false}) async {
    final artworkDir = track.source == 'online' ? p.dirname(track.filePath) : null;
    // TEMP (diagnostic « écritures croisées »): d'OÙ vient l'album qu'on va
    // attacher à cette piste. `_queueAlbumId` survit à l'album qui l'a posé —
    // c'est le suspect n° 1 des estampillages parasites.
    if (kDebugMode && track.albumId == null && _queueAlbumId != null) {
      debugPrint('[stamp] REPLI _queueAlbumId=$_queueAlbumId '
          'sur ${p.basename(track.filePath)} '
          '(meta="${track.metaAlbum ?? ''}")');
    }
    await _onFileReadyAsAlbum(
      track.filePath,
      track.displayTitle,
      artist:           track.artist,
      album:            track.metaAlbum,
      // The queue's id when this row has none — see [_queueAlbumId]. L'emprunt
      // passe par la vérification de NOM: ce site ne gardait rien du tout, et
      // estampillait l'album de la file sur n'importe quelle piste sans id.
      albumId:          track.albumId ?? _queueAlbumIdFor(track.metaAlbum),
      formatExt:        track.formatExt,
      onlineId:         track.onlineId,
      artworkUrl:       track.artworkUrl,
      artworkTargetDir: artworkDir,
      subsongIdx:       track.subsongIdx,
      durationS:        track.durationS,
      subsongCount:     track.subsongCount,
      adopt:            adopt,
    );
    // Origin: what the row STORES first (mig 52 — written when the album
    // was downloaded or the track played, i.e. when it was actually
    // known), and only then what the on-disk path says. The path fallback
    // is no longer gated on `source == 'online'`: that field is a default
    // on a row this shell synthesised from a directory listing, so a
    // downloaded album replayed from the recents rail lost its collection
    // while the very path it reads from spells `online/jw_gbs/…`.
    final (pathCollection, pathPlatform) =
        _albumContextFromPath(track.filePath, track.formatExt);
    // Le CHEMIN d'abord quand il sait, la ligne ensuite. Il dit où les
    // octets SONT (`online/<collection>/…/<plateforme>/…`), là où la valeur
    // stockée est une écriture passée — qui a pu être polluée: une
    // recherche d'origine d'album asynchrone estampillait la réponse sur le
    // morceau courant, si bien que deux sous-chansons d'un module Amiga de
    // modland portaient « hvsc / c64 », l'origine de Commando joué juste
    // avant. La course est fermée (voir _lookupAlbumContext), mais les
    // lignes fausses restaient et resservaient le mauvais placeholder à
    // chaque relance; `setTrackOrigin` écrasant colonne par colonne, lire
    // le chemin en premier les RÉPARE dès la lecture suivante.
    //
    // Le chemin ne répond que lorsqu'il porte vraiment l'information (une
    // collection au grain album, ou un dossier d'album par uuid, n'ont pas
    // de niveau plateforme), donc la ligne reste le repli utile.
    final trackCollection = (pathCollection ?? '').isNotEmpty
        ? pathCollection
        : track.collectionSlug;
    final trackPlatform = (pathPlatform ?? '').isNotEmpty
        ? pathPlatform
        : track.platformName;
    _controller.setAlbumContext(
        forPath: track.filePath,
        collectionSlug: trackCollection,
        platformName: trackPlatform,
        // Stored with the rest (mig 52) — it was the one header field
        // `_backfillIdentity` still went to the SERVER for, while the
        // tracklist had carried it all along.
        year: track.year);
    final ext = (track.formatExt ?? _pathExt(track.filePath)).toLowerCase();
    if (_kSidExts.contains(ext)) _applyLocalSidMeta(track.filePath);
  }

  // ── Gapless: arm the next queue entry on the native side ──────────────────
  // The staged track is opened by the producer thread the instant the current
  // decoder ends; the queue/UI flip happens later, when the LISTENER crosses
  // the boundary (onTrackHandoff). The adopt thunk captures everything the
  // flip needs at ARM time, so the handoff never re-resolves anything.
  int _armedIdx = -1;
  _QueueItem? _armedItem;
  Future<void> Function()? _armedAdopt;

  void _disarmNext() {
    _armedIdx = -1;
    _armedItem = null;
    _armedAdopt = null;
    _controller.clearNextTrack();
  }

  Future<void> _armNext() async {
    if (!_controller.audio.supportsGapless) {
      if (kDebugMode) debugPrint('[gapless] pas d\'armement: moteur sans relais');
      return;
    }
    // Same next-track rules as onTrackEnded, decided AHEAD of time.
    final mode = _controller.loopMode;
    if (mode == 2) {                                 // repeat-track: no end
      if (kDebugMode) debugPrint('[gapless] pas d\'armement: repeat-morceau');
      _disarmNext();
      return;
    }
    int next = -1;
    if (_queueIdx >= 0 && _queueIdx + 1 < _queue.length) {
      next = _queueIdx + 1;
    } else if (mode == 1 && _queue.length > 1) {
      next = 0;                                      // loop queue: wrap
    }
    if (next < 0) {
      if (kDebugMode) debugPrint('[gapless] pas d\'armement: fin de file');
      _disarmNext();
      return;
    }
    final item = _queue[next];

    String path;
    int subsongIdx;
    double? durationS;
    Future<void> Function() adopt;
    switch (item) {
      case _OnlineItem(:final result):
        // Deferred-expansion rows re-shape the queue when reached — that
        // cannot happen from a background handoff.
        if (item.deferExpand) {
          if (kDebugMode) debugPrint('[gapless] pas d\'armement: ${result.displayTitle} à déplier');
          _disarmNext();
          return;
        }
        // Already-downloaded only, resolved purely locally: the arming path
        // must never touch the network (that is _prefetchNextDownload's job —
        // once its download lands, the next _armNext call picks it up).
        final row = await LocalDb.instance
            .getTrackByOnlineId(result.songId, filename: result.filename);
        var fp = row?.filePath;
        if (fp == null || !await File(fp).exists()) {
          // Le MÊME test que le pré-téléchargement (_prefetchNextDownload):
          // le chemin où le fichier se range. Un fichier déjà là (album
          // téléchargé par un autre geste) n'a pas forcément de ligne
          // `tracks` — l'armement le croyait absent, le pré-téléchargement
          // le savait présent et ne réarmait donc jamais: pas de crossfade
          // vers lui (constaté dans une playlist, flac après un .it).
          final lp = result.localPath ?? await RewampDb.localPath(result);
          fp = await File(lp).exists() ? lp : null;
        }
        if (fp == null) {
          // Entrée d'ARCHIVE: le chemin attendu est le `.zip`, parti après
          // l'extraction — seul le téléchargement sait où le morceau a
          // atterri (« servie hors du chemin attendu »).
          final got = _prefetchedPaths[result.songId];
          if (got != null && await File(got).exists()) fp = got;
        }
        if (fp == null) {
          if (kDebugMode) debugPrint('[gapless] pas d\'armement: ${result.displayTitle} pas encore '
              'téléchargé (réarmé à son arrivée)');
          _disarmNext();
          return;
        }
        final file = fp;
        // The queue may have changed during the awaits.
        if (next >= _queue.length || !identical(_queue[next], item)) return;
        final sub = await RewampDb.archiveSubsongIndex(
            path: file, songId: result.songId, fallback: result.subsongIdx);
        final artworkDir = await RewampDb.artworkDirForResult(result);
        path = file;
        subsongIdx = sub;
        durationS =
            result.durationMs != null ? result.durationMs! / 1000.0 : null;
        adopt = () async =>
            _playResolvedOnline(result, file, sub, artworkDir, adopt: true);
      case _LocalItem(:final track):
        // Archive pas encore dépliée: la déplier PENDANT que le morceau
        // courant joue, puis réarmer sur sa première piste.
        if (isDeferredArchiveTrack(track)) {
          _disarmNext();
          unawaited(_expandDeferredArchive(item)
              .then((_) { if (mounted) _armNext(); }));
          return;
        }
        if (!await LocalRoots.instance.existsHere(track.filePath)) {
          if (kDebugMode) debugPrint('[gapless] pas d\'armement: ${p.basename(track.filePath)} absent');
          _disarmNext();
          // Dossier lié pas encore en cache: le mettre en scène PENDANT que
          // le morceau courant joue, puis réarmer — c'est le pré-téléchargement
          // du pauvre, et ce qui garde le gapless sur Android.
          if (LocalRoots.instance.isVirtuallyPresent(track.filePath)) {
            // Lot GÉNÉREUX: personne n'attend, et un relais gapless ne
            // repasse pas par le rattrapage des compagnons manquants.
            unawaited(LocalRoots.instance
                .materialize([track.filePath], generous: true)
                .then((ok) { if (ok.isNotEmpty && mounted) _armNext(); }));
          }
          return;
        }
        if (next >= _queue.length || !identical(_queue[next], item)) return;
        path = track.filePath;
        subsongIdx = track.subsongIdx;
        durationS = track.durationS;
        adopt = () async => _playResolvedLocal(track, adopt: true);
    }

    _armedIdx = next;
    _armedItem = item;
    _armedAdopt = adopt;
    if (kDebugMode) debugPrint('[gapless] armé: ${p.basename(path)} (durée ${durationS ?? '?'} s)');
    _controller.armNextTrack(
        path: path, subsongIdx: subsongIdx, durationS: durationS);
  }

  /// The listener just crossed into the staged track (native side already
  /// decodes it): advance the queue pointer and adopt — no reload, no gap.
  void _onTrackHandoff() {
    final idx = _armedIdx;
    final item = _armedItem;
    final adopt = _armedAdopt;
    _armedIdx = -1; _armedItem = null; _armedAdopt = null; // consumed
    if (adopt == null ||
        idx < 0 || idx >= _queue.length || !identical(_queue[idx], item)) {
      // The queue changed under a staged handoff that fired anyway (mutations
      // disarm, so this is belt-and-braces): reload through the normal path so
      // queue state and audio agree again.
      if (_queueIdx + 1 < _queue.length) unawaited(_playAt(_queueIdx + 1));
      return;
    }
    setState(() => _queueIdx = idx);
    _controller.updateQueueIdx(idx);
    _refreshQueueNav();
    unawaited(() async {
      await adopt();
      await _armNext();          // stage the following entry right away
      unawaited(_prefetchNextDownload());
      if (_radioPool.isNotEmpty) unawaited(_radioRefill());
    }());
  }

  Future<void> _playAt(int i, {int? revertTo}) async {
    _prefetchHeld = false;
    final carPlay = _carPlay;
    if (carPlay != null && (carPlay.connected || carPlay.playback.busy)) {
      try {
        await carPlay.playback.run(() => _playCarPlayAt(i));
      } on DownloadCancelledException {
        if (DownloadCancelToken.current != null) rethrow;
      } catch (error, stack) {
        if (DownloadCancelToken.current != null) rethrow;
        debugPrint('[carplay] playback failed: $error\n$stack');
        carPlay.reportPlaybackError();
      }
      return;
    }
    final prevIdx = revertTo ?? _queueIdx;
    _queueIdx = i;
    _controller.updateQueueIdx(i);
    _refreshQueueNav();
    final item = _queue[i];
    switch (item) {
      case _OnlineItem(:final result):
        // Deferred UADE entry reached: probe the (now needed anyway) download
        // and splice its real subsongs in, then restart at this index — which
        // is now a plain, already-expanded subsong entry.
        if (item.deferExpand &&
            UadeInfoService.isUadePath(result.filename) &&
            !_isResolvedSubsong(result)) {
          item.deferExpand = false; // once, even if the probe finds nothing
          var spliced = false;
          try {
            final path = await RewampDb.downloadToLibrary(result);
            // Ron Klaren joué par le moteur natif: la liste vient de la sonde
            // (UadeInfoService.isRonKlarenAt), pas de la songdb de CustomMade.
            final rk = UadeInfoService.isRonKlarenAt(path);
            final info =
                rk ? null : await UadeInfoService.instance.forPath(path);
            // playableSubsongs, not subsongs: the songdb marks some slots
            // NOSOUND (empty slot in the module), and queueing them gives a
            // silent, zero-length track.
            final playable = rk
                ? [
                    for (final x in _controller.audio.probeSubsongs(path))
                      UadeSubsong(
                          idx: x.subsongIdx,
                          lengthMs: (x.durationMs ?? 0) > 0
                              ? x.durationMs
                              : null),
                  ]
                : (info?.playableSubsongs ?? const <UadeSubsong>[]);
            if ((rk || info != null) && playable.length > 1 &&
                i < _queue.length && identical(_queue[i], item)) {
              final rows = [
                // Le numéro est la POSITION dans la liste jouable, jamais
                // l'idx: les slots NOSOUND en sont retirés, donc les deux
                // divergent après le premier trou et la même sous-chanson
                // recevrait deux noms selon le chemin qui la déplie.
                for (var k = 0; k < playable.length; k++)
                  result.withSubsong(playable[k].idx,
                      title: '${result.subsongTitleBase} (${k + 1})',
                      // Own length, never the container's: the catalogue row
                      // carries subsong 0's and withSubsong copies it.
                      durationMs: playable[k].lengthMs)
              ];
              // Radio: le fichier ne compte que pour UN morceau, tiré ici
              // puisque sa liste n'était pas connue au remplissage.
              final kept = item.radio ? [_radioEntryOf(rows)] : rows;
              _queue.replaceRange(i, i + 1, [
                for (final r in kept) item.inheritOrigin(_OnlineItem(r, _seq()))
              ]);
              _syncControllerQueue();
              _refreshQueueNav();
              spliced = true;
            }
          } catch (_) {/* fall through to normal single-file play */}
          // Le rejeu vit HORS du `try`, et ce n'est pas cosmétique: le catch
          // ci-dessus veut dire « la SONDE a échoué, joue le fichier seul ».
          // Une fois les sous-chansons épissées la sonde a réussi, donc un
          // échec du rejeu n'est plus de son ressort — le laisser dedans le
          // ferait retomber sur la lecture simple et jouerait DEUX fois.
          if (spliced) return _playAt(i);
        }
        try {
          final path       = await RewampDb.downloadToLibrary(result);
          final artworkDir = await RewampDb.artworkDirForResult(result);
          // RSN (snesmusic): the playlist row's subsongIdx doesn't know the
          // track's rank inside the .rsn — resolve it from the DB (written at
          // download). Other formats keep their own index.
          final subsongIdx = await RewampDb.archiveSubsongIndex(
              path: path, songId: result.songId, fallback: result.subsongIdx);
          _playResolvedOnline(result, path, subsongIdx, artworkDir);
        } on DownloadCancelledException {
          // The user aborted this download: stay on whatever plays, do NOT
          // auto-advance (skipping to the next track would start ANOTHER
          // download — the opposite of what the ✕ asked for) and do not count
          // it as a network failure.
          debugPrint('[queue] download cancelled at $i');
          _restoreQueueIdx(prevIdx);
          return;
        } on FormatUnsupportedException catch (e) {
          // The file failed to play. Before blaming the format, ask the server
          // whether it was REPLACED (same song_id, new download_url) — the file
          // may have been fixed since this queue row was built. If so, swap the
          // row for the fresh one and retry once (url converges → no loop).
          final fresh = await RewampDb.resolveReplacement(e, result);
          if (fresh != null && mounted && i < _queue.length) {
            debugPrint('[queue] $i replaced server-side — retrying');
            _queue[i] = item.inheritOrigin(_OnlineItem(fresh, _seq()));
            _syncControllerQueue();
            return _playAt(i, revertTo: prevIdx);
          }
          // Genuinely unsupported — say so explicitly (not "download failed")
          // and report the song. Advance so the queue keeps flowing, WITHOUT
          // counting toward the network-down threshold.
          _carPlayPlaybackFailed();
          debugPrint('[queue] unsupported format at $i: ${e.filename} .${e.ext}');
          _reportUnsupportedFormat(
            file: e.filename,
            ext: e.ext,
            songId: e.songId,
            subsongIndex: e.subsongIndex,
            detail: e.detail,
          );
          if (i + 1 < _queue.length) return _playAt(i + 1, revertTo: prevIdx);
          _restoreQueueIdx(prevIdx); // couldn't start anything → stay on what plays
          return;
        } catch (e) {
          // The file is GONE from the origin (404/403/410): report it
          // (download_failed) and skip — it is NOT a network outage, so it must
          // not count toward the network-down threshold or show the generic
          // "download failed" banner.
          if (e is DownloadHttpException && e.isGone) {
            // The ORIGIN is gone — but the server may since have added an R2
            // mirror (download_url unchanged, so resolveReplacement wouldn't
            // catch it). Refresh the source ONCE per song and retry via the new
            // mirror before giving up. The guard set stops a mirror that itself
            // 404s from looping.
            final sid = result.songId.split('#').first.split('?').first;
            if (sid.isNotEmpty && !_sourceRefreshedIds.contains(sid)) {
              _sourceRefreshedIds.add(sid);
              final fresh =
                  await RewampDb.refreshSongSource(result, triedUrl: e.url);
              if (fresh != null && mounted && i < _queue.length) {
                debugPrint('[queue] $i source refreshed after 404 — retrying');
                _queue[i] = item.inheritOrigin(_OnlineItem(fresh, _seq()));
                _syncControllerQueue();
                return _playAt(i, revertTo: prevIdx);
              }
            }
            _carPlayPlaybackFailed();
            debugPrint('[queue] file gone at $i (HTTP ${e.statusCode}): ${e.url}');
            _reportDownloadGone(result, e);
            if (i + 1 < _queue.length) return _playAt(i + 1, revertTo: prevIdx);
            _restoreQueueIdx(prevIdx);
            return;
          }
          // La tracklist nomme un fichier que l'archive ne contient pas
          // (« Atelier Annie »: six .mp3 annoncés, zéro livré). C'est un
          // défaut de CETTE piste, pas du réseau — et ces entrées sont
          // souvent CONSÉCUTIVES: les trois premières de cet album. Les
          // compter comme des pannes réseau arrêtait la file au seuil de
          // trois, avant même d'atteindre la piste 4, qui elle est là.
          if (e is ArchiveEntryMissingException) {
            debugPrint('[queue] absent de l\'archive à $i: ${e.filename}');
            if (e.songId != null && e.songId!.isNotEmpty) {
              RewampDb.reportSong(
                songId:       e.songId!,
                reason:       'download_failed',
                subsongIndex: e.subsongIndex > 0 ? e.subsongIndex : null,
                detail:       'tracklist names "${e.filename}", '
                    'absent from ${e.url}',
              );
            }
            if (i + 1 < _queue.length) return _playAt(i + 1, revertTo: prevIdx);
            _restoreQueueIdx(prevIdx);
            return;
          }
          // Download failed (network down/slow, timeout, 5xx…). Surface it and
          // auto-advance so the radio/queue keeps flowing — but stop after 3
          // consecutive failures (network is likely fully down).
          _carPlayPlaybackFailed();
          debugPrint('[queue] download error at $i: $e');
          _consecutiveDlFailures++;
          if (mounted) {
            AppSnack.show(context, context.l10n.shellDownloadFailedSkipping(result.displayTitle), duration: const Duration(seconds: 3));
          }
          if (_consecutiveDlFailures < 3 && i + 1 < _queue.length) {
            return _playAt(i + 1, revertTo: prevIdx);
          }
          if (mounted && _consecutiveDlFailures >= 3) {
            AppSnack.show(context, context.l10n.shellNetworkUnavailable, duration: const Duration(seconds: 4));
          }
          _restoreQueueIdx(prevIdx); // gave up → restore the playing track's index
          return;
        }
        _consecutiveDlFailures = 0;
      case _LocalItem(:final track):
        // Archive pas encore dépliée: ses pistes prennent sa place, puis la
        // position est rejouée — sur sa première piste, ou sur l'entrée
        // suivante si l'archive n'a rien donné.
        if (isDeferredArchiveTrack(track)) {
          await _expandDeferredArchive(item);
          if (!mounted) return;
          if (i < _queue.length) return _playAt(i, revertTo: prevIdx);
          _restoreQueueIdx(prevIdx);
          return;
        }
        // Dossier LIÉ: un fichier pas encore mis en scène (Android, cache SAF)
        // ou pas encore descendu (iOS, iCloud) le devient ICI. No-op sinon.
        if (!await LocalRoots.instance.existsHere(track.filePath)) {
          await LocalRoots.instance.materialize([track.filePath]);
        }
        // Cache d'archive purgé par l'OS (Caches/local_archives): ré-extraire
        // depuis l'archive d'origine (opened/) AVANT toute autre récupération
        // — le chemin demandé redevient valide tel quel. Un stat quand le
        // fichier est là, rien de plus.
        if (!await LocalRoots.instance.existsHere(track.filePath)) {
          await RewampDb.reExtractForMissingLocalPath(track.filePath);
        }
        // Membre d'une archive d'un dossier lié: son extraction vient de
        // servir (l'élagage du cache retire les plus anciennement jouées).
        unawaited(LocalRoots.instance.touchArchiveOfMember(track.filePath));
        if (track.onlineId != null &&
            !await LocalRoots.instance.existsHere(track.filePath)) {
          // The collection is derivable from where the file lives/lived
          // ('…/online/<collection>/…'), and it MATTERS: without it the album
          // re-resolution below falls back to a bare name, which matches
          // homonyms across collections. Costs nothing — the path is right here.
          final (pathColl, pathPlat) =
              _albumContextFromPath(track.filePath, track.formatExt);
          // An album-grain collection stores its files under
          // '…/online/<collection>/<albumKey>/…', and that key IS the album's
          // uuid whenever it was known at download time. Free, offline, and
          // exactly what the re-resolution needs — catalogueSongId() rejects
          // the fallback form (the album NAME) for us.
          //
          // The QUEUE's album is the LAST resort and only for a track that
          // actually belongs to an album — a track that does carries its NAME
          // too. `_queueAlbumId` outlives the album that set it, and here it
          // does not merely mislabel a row: this id DECIDES WHERE THE FILE IS
          // DOWNLOADED (_dirSegments files an identified album under its uuid).
          // A modland tune replayed after a jw_gbs album landed under that
          // album's uuid, so the same song existed at two paths — two entries
          // in the recents rail, and the one whose file was never written
          // there failed with "MISSING ON DISK". Same lesson as migration 48,
          // one level deeper.
          final pathFromDisk = () {
            final parts = track.filePath.split(p.separator);
            final i = parts.indexOf('online');
            return (i >= 0 && i + 2 < parts.length)
                ? catalogueSongId(parts[i + 2])
                : null;
          }();
          final pathAlbumId = track.albumId ??
              pathFromDisk ??
              _queueAlbumIdFor(track.metaAlbum);
          final r = SearchResult(
            songId:      track.onlineId!,
            collection:  pathColl ?? '',
            title:       track.displayTitle,
            filename:    p.basename(track.filePath),
            album:       track.metaAlbum,
            albumId:     pathAlbumId,
            formatExt:   track.formatExt ?? _pathExt(track.filePath),
            downloadUrl: null,
            fileSize:    0,
            year:        null,
            totalCount:  0,
            artistNames: track.artist != null ? [track.artist!] : const [],
            platform:    pathPlat,
            artworkUrl:  track.artworkUrl,
            subsongIdx:  track.subsongIdx,
          );
          if (!mounted) return; // File.exists() was awaited above
          final before = _controller.filePath;
          await downloadAndPlay(context, r, _onFileReadyAsAlbum,
              showUI: !(_carPlay?.connected ?? false));
          // ⚠️ downloadAndPlay returns once the load is REQUESTED (the decoder
          // opens off the UI thread): without this wait `filePath` is always
          // still `before`, and a track that did start had its counter put
          // back on the previous entry.
          await _controller.loadSettled;
          // downloadAndPlay swallows a FormatUnsupportedException (it shows the
          // message itself). If nothing new actually loaded, the counter is
          // stranded on this unplayable entry while the previous track still
          // plays — restore it to what's playing.
          if (_controller.filePath == before) _restoreQueueIdx(prevIdx);
          // This branch RETURNS, so it used to skip the prefetch at the end of
          // the method — and it is exactly the branch a playlist of not-yet
          // downloaded entries takes on EVERY track. Nothing was ever warmed:
          // each track downloaded when its turn came, with the gap that goes
          // with it. Warm the next one here too.
          _prefetchNextDownload();
          return;
        }
        await _playResolvedLocal(track);
    }
    _afterQueuePlayback();
  }

  void _afterQueuePlayback() {
    // A backfill may have just resolved the album id for this queue — keep it
    // so the NEXT track gets the link without its own lookup. ⚠️ Read once
    // THIS entry's load has settled: right after the request the controller
    // still describes the PREVIOUS track, whose album then leaked into the
    // queue. Not awaited in line — the prefetch below must not wait for it.
    final idxNow = _queueIdx;
    unawaited(() async {
      await _controller.loadSettled;
      if (!mounted || _queueIdx != idxNow) return;
      final resolvedAlbumId = _controller.currentAlbumId;
      if ((_queueAlbumId ?? '').isEmpty && (resolvedAlbumId ?? '').isNotEmpty) {
        _queueAlbumId   = resolvedAlbumId;
        // Le nom vient du MÊME backfill que l'id — c'est lui qui rendra
        // l'emprunt vérifiable pour les pistes suivantes.
        _queueAlbumName = _controller.currentAlbum;
      }
    }());
    // Now that this entry is playing, warm the next real download so advancing
    // to it (last subsong / next album) doesn't stall. Fire-and-forget.
    _prefetchNextDownload();
    // Radio: top the rolling window back up and trim the tail. Fire-and-forget
    // (it downloads/extracts the next album in the background while this plays).
    if (_radioPool.isNotEmpty) unawaited(_radioRefill());
    // Autoplay (∞): la file touche-t-elle à sa fin ? Rempli AVANT, pour que
    // le pré-téléchargement du premier ajouté ait le temps d'atterrir.
    unawaited(_maybeFillAutoplay());
    unawaited(_maybeFillStation());
  }

  /// Safety net for a file that downloaded fine but the native decoder refused
  /// (corrupt module, or a mis-tagged row asking for a `?subsong=N` the file
  /// doesn't have). Without it the queue stalls silently on that entry. Skips
  /// forward one entry, capped at 3 consecutive decode failures so a run of bad
  /// rows can't spin through the whole queue. A success clears the count.
  /// Dernier chemin pour lequel on a prévenu « MIDI MT-32 sans ROMs », pour
  /// ne le dire qu'UNE fois par piste (un tick de file ne rejoue pas le
  /// bandeau).
  String? _mt32WarnedPath;

  /// Un MIDI écrit pour MT-32 qui se joue ici sur la SoundFont GM: le natif
  /// a traduit ses numéros de programme (table ScummVM) et le dit par
  /// `midiMt32Fallback`. L'utilisateur, lui, entend une approximation — et
  /// sans ce bandeau il n'a aucun moyen de savoir POURQUOI ça sonne autre
  /// chose, ni qu'importer les ROMs Roland y changerait tout.
  void _maybeWarnMt32Fallback() {
    if (!mounted) return;
    final path = _controller.filePath;
    if (path == null || path == _mt32WarnedPath) return;
    if (!_controller.audio.midiMt32Fallback) return;
    _mt32WarnedPath = path;
    AppSnack.show(context, context.l10n.playbackMt32NoRoms,
        duration: const Duration(seconds: 6));
  }

  void _onLoadResult(bool ok) {
    if (!ok && (_carPlay?.playback.busy ?? false)) return;
    if (!ok) _carPlayPlaybackFailed();
    if (ok) {
      _consecutiveLoadFailures = 0;
      _lastGoodIdx = _queueIdx;   // this entry is now genuinely playing
      _maybeWarnMt32Fallback();
      // Gapless: a track just started (plain load or adoption) — stage the
      // one that should follow it.
      unawaited(_armNext());
      return;
    }
    if (_controller.lastLoadMissingOnDisk) {
      // Not a format problem: the file is not on this device. Saying
      // "unsupported format" here was wrong twice - it names the wrong cause,
      // and it filed a `no_playback` report against a track that plays fine
      // wherever its file actually is.
      final path = _controller.lastLoadPath;
      if (mounted) {
        AppSnack.show(
          context,
          context.l10n
              .playbackFileMissing(path == null ? '' : p.basename(path)),
          duration: const Duration(seconds: 4),
        );
      }
    } else if (_controller.lastLoadCode == RewampAudio.kErrorBusy) {
      // Le moteur était OCCUPÉ (verrou tenu plus de 5 s): rien n'a été
      // essayé, ce n'est pas un défaut du fichier — ne rien rapporter.
      debugPrint('[AppShell] load gave up on BUSY: ${_controller.lastLoadPath}');
    } else {
      // The file is there and the native decoder REFUSED it (unsupported or
      // corrupt format, or a bad ?subsong=N). Name it explicitly and report it.
      _reportUnplayable();
    }

    // A single (non-queue) play, or an empty/invalid queue → nothing to skip to.
    if (_queue.isEmpty || _queueIdx < 0 || _queueIdx >= _queue.length) return;
    _consecutiveLoadFailures++;
    if (_consecutiveLoadFailures < 3 && _queueIdx + 1 < _queue.length) {
      _playAt(_queueIdx + 1, revertTo: _lastGoodIdx);
    } else {
      // Gave up (this was a manual jump to an unplayable entry, or a run of
      // bad rows): put the counter/highlight back on what's actually playing.
      _restoreQueueIdx(_lastGoodIdx);
    }
  }

  /// Names the unplayable file (filename + extension) in a snackbar and reports
  /// it to the server (report_song) with the client version/build + OS/device,
  /// so a targeted format bug can be reproduced. Online tracks only carry a song
  /// UUID; local files can't be reported (no p_song_id).
  void _reportUnplayable() {
    final ctrl = _controller;
    final path = ctrl.lastLoadPath;
    if (path == null) return;
    final file = p.basename(path);
    final ext = (ctrl.lastLoadFormatExt != null &&
            ctrl.lastLoadFormatExt!.isNotEmpty)
        ? ctrl.lastLoadFormatExt!
        : p.extension(path).replaceFirst('.', '');
    _reportUnsupportedFormat(
      file: file,
      ext: ext,
      songId: ctrl.lastLoadOnlineId,
      subsongIndex: ctrl.lastLoadSubsongIdx,
      detail: 'decode refused: $file (.$ext) rc=${ctrl.lastLoadCode}',
    );
  }

  /// Shows the explicit "unsupported format" snackbar (file + ext) and reports
  /// the song. Shared by the native-decode-refused path (_reportUnplayable) and
  /// the download-layer FormatUnsupportedException path (queue play). Local
  /// files have no song UUID → report skipped (report_song's p_song_id is a FK).
  void _reportUnsupportedFormat({
    required String file,
    required String ext,
    String? songId,
    int subsongIndex = 0,
    String detail = '',
  }) {
    if (mounted) {
      AppSnack.show(
        context,
        context.l10n.playbackFormatUnsupported(file, ext),
        duration: const Duration(seconds: 3),
      );
    }
    // Strip any synthetic suffix ('<uuid>#<i>' expanded subsong,
    // '<uuid>?subsong=N') to a bare UUID; carry the subsong index separately.
    if (songId == null || songId.isEmpty) return;
    final id = songId.split('#').first.split('?').first;
    if (id.isEmpty) return;
    RewampDb.reportSong(
      songId:       id,
      reason:       'no_playback',
      subsongIndex: subsongIndex > 0 ? subsongIndex : null,
      detail:       detail.isNotEmpty ? detail : 'unsupported: $file (.$ext)',
    );
  }

  /// A queue entry whose file is GONE from the origin (HTTP 404/403/410):
  /// snackbar + report_song with reason `download_failed`. Online rows only
  /// (local files carry no song UUID).
  void _reportDownloadGone(SearchResult r, DownloadHttpException e) {
    final file = p.basename(r.filename);
    if (mounted) {
      AppSnack.show(
        context,
        context.l10n.playbackFileGone(file),
        duration: const Duration(seconds: 3),
      );
    }
    final songId = r.songId.split('#').first.split('?').first;
    if (songId.isEmpty) return;
    RewampDb.reportSong(
      songId:       songId,
      reason:       'download_failed',
      subsongIndex: r.subsongIdx > 0 ? r.subsongIdx : null,
      detail:       'HTTP ${e.statusCode} at ${e.url}',
    );
  }

  /// Warms the NEXT real download while the current entry plays, so reaching the
  /// last subsong/track of an album (or the last entry before the next file)
  /// doesn't stall waiting on a download. Scans forward for the first queue
  /// entry NOT already on disk — entries that resolve to an already-downloaded
  /// file (other subsongs of the current file, other tracks of an extracted
  /// archive) are skipped — and prefetches just that ONE (never the whole
  /// queue). Fire-and-forget, guarded, at most one prefetch in flight.
  /// Enchaîne sur le manquant SUIVANT dès qu'un pré-téléchargement a atterri.
  ///
  /// C'est toute la différence entre les deux modes du réglage
  /// `queuePrefetchAll`: un SEUL téléchargement court à la fois dans les deux
  /// cas — c'est la charge qu'on borne, pas le nombre de morceaux — mais
  /// « suivant seulement » attend le prochain changement de piste pour
  /// relancer, là où « toute la file » repart aussitôt. Sans ce chaînage, une
  /// file de vingt morceaux n'en pré-chargeait qu'UN: le vingtième se
  /// téléchargeait à son tour, au moment précis où il fallait l'entendre.
  ///
  /// ⚠️ La récursion se termine par construction: chaque tour consomme une
  /// entrée — elle est sur le disque, elle est dans `_prefetchFailed`, ou elle
  /// est dans `_prefetchDone` — et la boucle s'arrête au bout de la file. Un
  /// écran démonté l'arrête aussi.
  ///
  /// Les TROIS jeux sont nécessaires, et l'oubli du dernier a coûté une boucle
  /// infinie: une entrée peut être SERVIE sans jamais apparaître au chemin
  /// sondé (ligne de catalogue nommant l'archive), donc « sur le disque » et
  /// « en échec » ne partitionnent pas les issues.
  /// Un fichier vient d'arriver: si rien n'est armé pour le gapless, le
  /// suivant peut l'être MAINTENANT. `_armNext` n'arme que ce qui est déjà
  /// sur le disque, et le suivant d'un AUTRE album ne l'est presque jamais au
  /// début du morceau courant — sans ce réarmement il ne l'était jamais avant
  /// la fin, qui se faisait donc par rechargement: ni gapless ni crossfade
  /// (constaté SID → openmpt, openmpt → vgmstream; même album = déjà là).
  /// Où le pré-téléchargement a RÉELLEMENT posé chaque morceau (songId →
  /// chemin): pour une entrée d'archive ce n'est pas le chemin que l'on
  /// devine depuis la ligne, et l'armement gapless en a besoin.
  final Map<String, String> _prefetchedPaths = {};

  void _rearmAfterPrefetch() {
    if (!mounted || _armedItem != null) return;
    unawaited(_armNext());
  }

  void _chainPrefetch() {
    if (!mounted) return;
    if (!UserSettings.instance.queuePrefetchAll) return;
    unawaited(_prefetchNextDownload());
  }

  /// Vrai après un « Annuler » de l'utilisateur, jusqu'au prochain morceau
  /// qu'il lance lui-même (_playAt): pré-télécharger la suite d'une file dont
  /// il vient d'arrêter le téléchargement, c'est le refaire dans son dos.
  bool _prefetchHeld = false;

  void _onAmbientCancel() => _prefetchHeld = true;

  Future<void> _prefetchNextDownload() async {
    if (_prefetchHeld) {
      debugPrint('[prefetch] suspendu (annulation de l\'utilisateur)');
      return;
    }
    for (var j = _queueIdx + 1; j < _queue.length; j++) {
      final it = _queue[j];
      // A local row whose file is NOT on disk but which carries a catalogue id
      // (a playlist entry queued before its download — see LocalPlaylistScreen
      // ._queueTracks). "Local items are already on disk" stopped being true
      // the day a playlist could queue what it had not fetched yet, and the
      // download then only started when the track's turn came, mid-gap.
      if (it is _LocalItem) {
        final t  = it.track;
        final id = t.onlineId;
        if (id == null || id.isEmpty) continue;   // a file of the user's own
        if (await File(t.filePath).exists()) continue;
        final rec = await LocalDb.instance.getTrackByOnlineId(id);
        if (rec != null && await File(rec.filePath).exists()) continue;
        // Keyed by song id rather than by path: the row's path is a guess
        // until the catalogue answers (the snapshot's file name, or the title).
        if (_prefetchFailed.contains(id)) continue;
        if (_prefetchDone.contains(id)) continue;   // déjà servie ce tour-ci
        if (_prefetchingPath == id) return;
        _prefetchingPath = id;
        debugPrint('[prefetch] warming entry $j (catalogue id $id)');
        unawaited(Future(() async {
          // The row carries no download url — only the id — so the playable
          // one has to come from the catalogue first, exactly as the play path
          // does through downloadAndPlay.
          //
          // `get_song_entry` (mig 235) rend directement l'ENTRÉE — membre par
          // son basename, repli radical serveur inclus — là où il fallait
          // getSongContext (qui répond par le CONTENEUR) puis un
          // rétrécissement client. Un appel au lieu de deux, et introuvable =
          // null explicite, jamais une autre piste. Repli sur l'ancien chemin
          // pour un serveur antérieur à la migration.
          final row = await RewampDb.getSongEntry(id,
                  fileName: p.basename(t.filePath)) ??
              await () async {
                final ctx = (await RewampDb.getSongContext(id))?.song;
                if (ctx == null) throw StateError('no context for $id');
                return RewampDb.narrowedToMember(ctx, id,
                    wantFileName: p.basename(t.filePath));
              }();
          await RewampDb.downloadToLibrary(row);
        }).then((_) {
          _prefetchDone.add(id);
        }, onError: (e) {
          // Logged, not silent: a prefetch that never fires is invisible from
          // the UI — the track simply downloads late, which reads as "prefetch
          // does not work" with nothing to go on.
          debugPrint('[prefetch] $id FAILED: $e');
          // A CANCEL is not a bad file: blacklisting it would keep this track
          // from ever being prefetched again this session.
          if (e is! DownloadCancelledException) _prefetchFailed.add(id);
        }).whenComplete(() {
          if (_prefetchingPath == id) _prefetchingPath = null;
          _rearmAfterPrefetch();
          _chainPrefetch();
        }));
        return;   // one download ahead, same rule as below
      }
      if (it is! _OnlineItem) continue; // nothing to fetch for the rest
      final r  = it.result;
      final lp = r.localPath ?? await RewampDb.localPath(r);
      if (await File(lp).exists()) continue; // same album/file → nothing to fetch
      // Archive tracks (RSN): _localPath is a per-track .spc that never exists,
      // so the DB-recorded real path (the .rsn) is the actual "downloaded?"
      // probe — without it every next entry re-ran album metadata fetches.
      final rec = await LocalDb.instance
          .getTrackByOnlineId(r.songId, filename: r.filename);
      if (rec != null && await File(rec.filePath).exists()) continue;
      if (_prefetchFailed.contains(lp)) continue; // known-bad → try the one after
      if (_prefetchDone.contains(lp)) continue;   // déjà servie ce tour-ci
      if (_prefetchingPath == lp) return;    // already prefetching this one
      _prefetchingPath = lp;
      unawaited(RewampDb.downloadToLibrary(r).then(
        (path) {
          _prefetchDone.add(lp);
          _prefetchedPaths[r.songId] = path;
          // Une réussite qui ne se pose pas au chemin sondé est une anomalie
          // de DONNÉE (la ligne nomme l'archive, ou l'archive et le catalogue
          // ne s'accordent pas sur l'extension), pas une erreur: on la nomme
          // pour qu'elle soit lisible, sans la traiter en échec.
          if (path != lp) {
            debugPrint('[prefetch] ${r.displayTitle}: servie hors du chemin '
                'attendu ($lp) → $path');
          }
        },
        // Block body, not `=> _prefetchFailed.add(lp)`: Set.add returns bool,
        // but this then() yields Future<void> and a Future.then error handler
        // must return the future's own type — the bool tripped a runtime
        // "error handler must return a value of the returned future's type".
        onError: (e) { if (e is! DownloadCancelledException) _prefetchFailed.add(lp); },
      ).whenComplete(() {
        if (_prefetchingPath == lp) _prefetchingPath = null;
        _rearmAfterPrefetch();
        _chainPrefetch();
      }));
      return; // one at a time; _chainPrefetch decides whether to continue
    }
  }

  /// Replaces the queue with online [songs] and starts playback at [startIndex].
  /// Subsong entries for one album track. Server-known counts (vgmrips/gme etc.)
  /// expand for free; a UADE file whose count the server doesn't know is resolved
  /// via the audacious-uade songdb (md5) after download — so an album's
  /// multi-subsong module (e.g. cust.FirstSamurai, 4 tunes) queues all of them,
  /// matching the local-browser behaviour. Falls back to [s] when single/unknown.
  /// The row ALREADY designates one subsong — expanding it again is always
  /// wrong. Two markers, both minted by this app, and every expansion decision
  /// must consult BOTH: they were duplicated at three sites and drifted apart,
  /// which is how a 21-entry playlist queued 61 rows, then 41 once the deferred
  /// path was the only one left disagreeing.
  ///
  ///   - synthetic `<uuid>#<i>` id — expandContainerAlbum,
  ///     subsongRowsFromServer, a playlist entry pinned by `ext_ref`;
  ///   - `resolvedSubsong` — ContainerSubsongScreen et narrowedToFile. Ce
  ///     drapeau vivait DANS `subsongCount` (== 1), qui décrit pourtant le
  ///     FICHIER et pas la ligne: une sous-chanson de `.sid` sortait à 1 et se
  ///     lisait comme « fichier à une seule sous-chanson ».
  ///
  /// Re-expanding such a row also regenerates a raw 0..count-1 index, dropping
  /// the server's real numbering (International Karate MSX's first track is KSS
  /// subsong 6, not 0).
  static bool _isResolvedSubsong(SearchResult r) =>
      r.songId.contains('#') || r.resolvedSubsong;

  /// Une ligne de palmarès (`topSubsongIndex` posé) est un conteneur qui
  /// désigne son entrée la plus écoutée: ses sous-chansons dépliées sont
  /// TOURNÉES pour démarrer là — même règle que le sous-chant de départ d'un
  /// SID (rotateToDefaultSubsong), jamais une coupe. Entrée introuvable (slot
  /// muet retiré, fichier changé) ⇒ liste inchangée, index 0.
  static List<SearchResult> _rotateToTopEntry(
      SearchResult container, List<SearchResult> rows) {
    final top = container.topSubsongIndex;
    if (top == null || rows.length < 2) return rows;
    return rotateToDefaultSubsong(
        rows, rows.indexWhere((x) => x.subsongIdx == top));
  }

  Future<List<SearchResult>> _subsongEntries(SearchResult s,
      {bool eager = true}) async {
    if (_isResolvedSubsong(s)) return [s];
    // Server already knows the per-subsong tracklist (real titles/durations,
    // and — critically — the correct subsong numbering incl. the joshw
    // NSF 1-based/GBS 0-based offset). A naive s.withSubsong(i) loop below
    // copies the CONTAINER's own title onto every row (blank/wrong titles)
    // and uses the raw 0..count-1 loop index with no offset correction
    // (starts the queue on the wrong physical subsong). Match
    // RewampDb.expandContainerAlbum's own preference for this data.
    // (Même question que l'écran d'album, qui affiche ce dépliage — voir
    // RewampDb.expandsFromServerTracklist; la ligne résolue est sortie plus
    // haut.)
    if (RewampDb.expandsFromServerTracklist(s)) {
      return RewampDb.subsongRowsFromServer(s);
    }
    int count = s.subsongCount ?? 0;
    List<int>? idxs;
    // Per-subsong lengths, when a source knows them (UADE songdb). The
    // catalogue row carries ONE duration — the container's, which is subsong
    // 0's — and withSubsong COPIES it, so without this every subsong of a
    // 22-tune TFMX claimed the length of the first.
    Map<int, int>? lensMs;
    // UADE: the songdb OWNS the subsong list — its real idx values (min_subsong
    // is not always 0), its NOSOUND filtering (an empty slot in the module) and
    // its per-subsong lengths. The generic 0..count-1 loop below has none of
    // that, so every UADE file goes through the probe...
    //
    // ...except an already-resolved row, which returned above
    // (_isResolvedSubsong). The server's own track_count is songdb-derived
    // (verified on modland: 22 for mdat.monkey island, 5 for mdat.jim power
    // end, 1 for mdat.apidya (load)), so a 1 there really is a single-subsong
    // file, not "unknown".
    //
    // Probing means downloading the module, so for a big playlist only the
    // started track (+ the next) is probed EAGERLY; the others are enqueued as
    // ONE deferred entry (see _OnlineItem.deferExpand) and expanded when
    // reached — the download they need to play doubles as the probe.
    final isUade = UadeInfoService.isUadePath(s.filename);
    if (isUade && !eager) {
      return [s];
    }
    if (isUade) {
      try {
        final path = await RewampDb.downloadToLibrary(s);
        // Ron Klaren joué par le moteur natif (portage NostalgicPlayer): la
        // liste et les durées viennent de la SONDE, et son compte fait foi
        // même à 1 — celui du catalogue a été mesuré par le player CustomMade
        // d'UADE. Voir UadeInfoService.isRonKlarenAt.
        if (UadeInfoService.isRonKlarenAt(path)) {
          final subs = _controller.audio.probeSubsongs(path);
          if (subs.isNotEmpty) {
            idxs  = [for (final x in subs) x.subsongIdx];
            count = idxs.length;
            lensMs = {
              for (final x in subs)
                if ((x.durationMs ?? 0) > 0) x.subsongIdx: x.durationMs!,
            };
          }
        } else {
          final info = await UadeInfoService.instance.forPath(path);
          final playable = info?.playableSubsongs ?? const [];
          if (info != null && playable.length > 1) {
            idxs = playable.map((e) => e.idx).toList();
            count = idxs.length;
            lensMs = {
              for (final e in playable)
                if ((e.lengthMs ?? 0) > 0) e.idx: e.lengthMs!,
            };
          }
        }
      } catch (_) {}
    }
    // Même forme que la branche UADE ci-dessus, et pour la même raison: le
    // serveur ne compte pas ces formats (`track_count: 1` par DÉFAUT, pas par
    // constat — voir RewampDb.kNativeCountedContainerFormats), donc seul le
    // décodeur sait. Sans cette branche un `.adl` téléchargé jouait sa
    // sous-chanson 0, qui est la routine d'ARRÊT du pilote Westwood: RIEN,
    // alors que le même fichier importé localement jouait ses 43 morceaux.
    //
    // ⚠️ La liste est CREUSE: on garde les index RENDUS, jamais 0..count-1.
    // Et une tracklist serveur qui ne fait que NOMMER le fichier
    // (RewampDb.isFileOnlyTracklist): le décodeur seul connaît la liste.
    final nativeCounted =
        RewampDb.isNativeCounted(s) || RewampDb.isFileOnlyTracklist(s);
    if (nativeCounted && !eager) return [s];   // même report que UADE
    if (nativeCounted) {
      try {
        final path = await RewampDb.downloadToLibrary(s);
        final subs = _controller.audio.probeSubsongs(path);
        if (subs.length > 1) {
          idxs  = [for (final x in subs) x.subsongIdx];
          count = idxs.length;
          lensMs = {
            for (final x in subs)
              if ((x.durationMs ?? 0) > 0) x.subsongIdx: x.durationMs!,
          };
        }
      } catch (_) {}
    }
    // SID per-subsong STIL titles are filled ASYNC by _applyLocalSidMeta after
    // playback starts — NOT here: doing the download + get_sid_info RPC inline
    // blocked the queue build (a visible pause before a rail SID started). The
    // numbered fallback below is shown until STIL arrives.
    if (count > 1) {
      // ⚠️ Pas `0..count-1` d'office: SNDH et sc68 numérotent à partir de 1
      // (voir RewampDb.kOneBasedSubsongExts).
      final list =
          idxs ?? RewampDb.genericSubsongIndices(s.formatExt, count);
      // No per-subsong metadata → still number the rows so they're distinct.
      // Le numéro est la POSITION dans la liste, pas l'index de sous-chanson:
      // une liste UADE a ses slots NOSOUND retirés, et c'est la position que
      // porte le nom partout ailleurs.
      final rows = [
        for (var k = 0; k < list.length; k++)
          s.withSubsong(list[k],
              title: '${s.subsongTitleBase} (${k + 1})',
              durationMs: lensMs?[list[k]]),
      ];
      // Réglages → Lecture: écarter les sous-chansons trop courtes. Cette
      // fonction n'a que des appelants qui REMPLISSENT la file, et ce qu'elle
      // rend est par construction un jeu de sous-chansons d'UN fichier — les
      // deux conditions du filtre. La numérotation, elle, reste celle de la
      // liste ENTIÈRE: le nom d'une sous-chanson ne doit pas dépendre d'un
      // réglage local (il est persisté, et deux appareils le compareraient).
      final (kept, _) = filterQueueSubsongs<SearchResult>(rows, null,
          minMs: minSubsongMs,
          fileKey: (r) => '${r.songId.split('#').first}|${r.localPath ?? ''}',
          durationMs: (r) => r.durationMs);
      return kept;
    }
    return [s];
  }


  Future<void> _startAlbumQueue(
    BuildContext ctx,
    List<SearchResult> songs, {
    int? startIndex,
  }) =>
      // Extraction de l'album PUIS lecture de la 1re piste: une seule chaîne
      // d'annulation — « Annuler » pendant l'extraction ne doit pas laisser la
      // lecture relancer une descente sur un jeton neuf.
      RewampDb.playPathScope(
          () => _startAlbumQueueImpl(ctx, songs, startIndex: startIndex));

  Future<void> _startAlbumQueueImpl(
    BuildContext ctx,
    List<SearchResult> songs, {
    int? startIndex,
  }) async {
    if (songs.isEmpty) return;
    // « … → ensuite / à la fin » d'une rangée tout lire (withQueuePlacement):
    // AJOUTER au lieu de remplacer. Sans rien en cours, c'est une lecture —
    // _onAlbumQueueAdd ne revient ici que dans ce cas, donc pas de boucle.
    final placement = takeQueuePlacement();
    if (placement != null && (_queue.isNotEmpty || _controller.hasFile)) {
      await _onAlbumQueueAdd(songs, atEnd: placement);
      return;
    }
    _exitRadio();
    _exitStation();
    // Réglages → Lecture: écarter les sous-chansons trop courtes. Posé au
    // REMPLISSAGE de la file — voir _filterQueueSubsongs et min_subsong.dart.
    (songs, startIndex) = filterQueueSubsongs(songs, startIndex,
        minMs: minSubsongMs,
        fileKey: (r) => '${r.songId.split('#').first}|${r.localPath ?? ''}',
        durationMs: (r) => r.durationMs);
    // A single multi-subsong file played whole ("Lire tous les subsongs") — the
    // queue is one container's subsongs. Remember it so the player offers the
    // subsong-list link. A real multi-file album leaves this null.
    // Single-FILE multi-subsong container only (SID/NSF/HES…) → offers the
    // subsong link. A PSF/archive album expands to many distinct files (Wild
    // Arms = 86 psf/ogg/xa) — that's an album, not a subsong container.
    //
    // « Une file d'un seul élément » ne suffit PAS comme critère: taper une
    // sous-chanson dans la liste enfile désormais TOUTES les sous-chansons du
    // fichier (sinon la lecture s'arrête au bout d'une), et le lien vers cette
    // liste disparaissait alors du lecteur — avec lui le nom affiché, le repli
    // sur le tag album du moteur étant coupé dès qu'un album_id est présent.
    // Ce qui compte, c'est que toutes les entrées soient des sous-chansons du
    // MÊME fichier: c'est un conteneur, quelle que soit la longueur de la file.
    final firstId = songs.first.songId.split('#').first;
    final oneFile = songs.every((s) =>
        s.songId.split('#').first == firstId &&
        s.localPath == songs.first.localPath);
    _playingContainer = (oneFile &&
            RewampDb.isContainerRow(songs.first) &&
            !RewampDb.isPsfArchiveAlbum(songs))
        ? (songs.first.subsongIdx != 0 ? songs.first.withSubsong(0) : songs.first)
        : null;

    // Archive album whose real per-track files only exist after extraction:
    // extract FIRST and reorder `songs` to the archive's true contents, so
    // songs[startIndex] resolves to the RIGHT file even on the very first
    // (pre-download) play. Idempotent — skipped once files are on disk (that's
    // why a re-launch already worked). One helper dispatches PSF vs zip.
    songs = await RewampDb.ensureAlbumExtracted(songs);
    // L'extraction peut DÉPLIER: une ligne conteneur seule (album d'UN
    // fichier — Ikari (MSX), un .kss) entre ici à une ligne, que le filtre du
    // haut ne regarde pas, et en ressort à 42 sous-chansons dont 31 bruitages.
    // Même filtre, repassé sur la liste RÉELLE (sans effet s'il a déjà agi).
    (songs, startIndex) = filterQueueSubsongs(songs, startIndex,
        minMs: minSubsongMs,
        fileKey: (r) => '${r.songId.split('#').first}|${r.localPath ?? ''}',
        durationMs: (r) => r.durationMs);

    // Plafond de file. La fenêtre gardée CONTIENT la piste demandée — couper
    // bêtement aux N premières casserait « lire l'album à partir de la piste
    // 600 » — et le plafonnement se DIT (jamais de troncature silencieuse).
    if (songs.length > kQueueLimit) {
      final si = (startIndex ?? 0).clamp(0, songs.length - 1);
      final from = math.min(si, songs.length - kQueueLimit);
      songs = songs.sublist(from, from + kQueueLimit);
      if (startIndex != null) startIndex = si - from;
      if (mounted) {
        AppSnack.show(context, context.l10n.queueLimitReached(kQueueLimit),
            duration: const Duration(seconds: 4));
      }
    }

    final startTrack = (startIndex ?? 0).clamp(0, songs.length - 1);
    // Expand each track into its subsongs, tracking where the started track
    // lands. Only the started track (+ the immediate next) is expanded EAGERLY;
    // a non-eager UADE file whose subsong count the server doesn't know stays a
    // single DEFERRED entry, so starting a huge playlist never downloads every
    // Amiga module up front just to count subtunes. Deferred entries expand when
    // reached (_playAt) — the download they need to play doubles as the probe.
    final items = <_OnlineItem>[];
    int idx = 0;
    for (var t = 0; t < songs.length; t++) {
      if (t == startTrack) idx = items.length;
      final eager = t == startTrack || t == startTrack + 1;
      final rows  = _rotateToTopEntry(
          songs[t], await _subsongEntries(songs[t], eager: eager));
      final deferred = !eager &&
          rows.length == 1 &&
          UadeInfoService.isUadePath(rows.first.filename) &&
          !_isResolvedSubsong(rows.first);
      for (final r in rows) {
        items.add(_OnlineItem(r, _seq(), deferExpand: deferred));
      }
    }
    if (items.isEmpty) return;
    idx = idx.clamp(0, items.length - 1);
    // Shuffle mode ON: the fresh queue starts shuffled too. On a plain "play
    // all" (no explicit startIndex) the FIRST played track/subsong is random as
    // well — otherwise track/subsong 1 always led. When the user tapped a
    // specific track, keep that one first and only shuffle its neighbours
    // (done via _shuffleQueue below, which pins _queueIdx).
    if (_shuffleEnabled && startIndex == null) {
      items.shuffle();
      idx = 0;
    }
    final expanded = [for (final it in items) it.result];
    _queue
      ..clear()
      ..addAll(items);
    _prefetchFailed.clear();
    _prefetchDone.clear();
    _queueIdx = idx;
    if (_shuffleEnabled && startIndex != null) _shuffleQueue();
    _syncControllerQueue();
    _refreshQueueNav();
    songs = expanded; // subsequent album-context lookup uses the expanded list
    // Extraction + subsong probing were awaited above; the caller's context may
    // have been disposed meanwhile (downloadAndPlay shows SnackBars with it).
    if (!ctx.mounted) return;
    await downloadAndPlay(ctx, songs[idx], _onFileReadyAsAlbum);
    // Annulé par l'utilisateur pendant ce geste: rien de plus — ni la
    // relecture du chemin ci-dessous (un SECOND downloadToLibrary, qui
    // relançait la descente), ni le pré-téléchargement de la suite.
    if (DownloadCancelToken.current?.isCancelled ?? false) return;
    // downloadAndPlay is a generic helper with no controller access, so set the
    // album context here. Use the on-disk path for platform — server browse
    // often returns null platform per track (jw_psf), so songs[idx].platform
    // would otherwise leave the full-screen player showing a null platform.
    // On download failure downloadAndPlay already surfaced the error — skip.
    try {
      final path = await RewampDb.downloadToLibrary(songs[idx]);
      final (col, plat) = _albumContextFromPath(path, songs[idx].formatExt);
      _controller.setAlbumContext(
          collectionSlug: col ?? songs[idx].collection,
          platformName:   plat ?? songs[idx].platform,
          forPath: path);
      // SID: fill per-subsong STIL titles/durations into the queue + live track
      // asynchronously (kept OFF the play path so it never delays start).
      final ext = (songs[idx].formatExt).toLowerCase();
      if (_kSidExts.contains(ext)) _applyLocalSidMeta(path);
      // Write the WHOLE tracklist down while we hold it, instead of letting
      // each track's identity appear only once it has been played. This is the
      // same helper the album screen and the favourites catch-up already use;
      // it simply was never called on the path that DOWNLOADS an album, so a
      // track replayed from the recents rail before its first play had no row,
      // no id and no collection. Off the play path — the queue is already
      // running — and errors stay silent, it is a cache.
      // No `songs.length > 1` gate: `songs` is the EXPANDED list, so a
      // single multi-subsong container (a .gbs album = one file, sixteen
      // subtunes) arrives here as sixteen rows — but a one-track album arrives
      // as one, and writing that single row costs nothing while sparing it the
      // same identity-less replay.
      final albumName = songs[idx].album;
      if (albumName != null && albumName.isNotEmpty) {
        // ⚠️ Seulement les lignes de CET album. `songs` peut être une liste
        // MÊLÉE (reprise de session, rangée « tout lire », playlist): tout
        // matérialiser sous l'album de la piste lancée étiquetait Donkey
        // Kong 64 « Ikari (MSX) », et rejouer l'album depuis les récents
        // enfilait 633 morceaux (mig locale 82 = réparation).
        final cur = songs[idx];
        final own = [
          for (final r in songs)
            if ((cur.albumId?.isNotEmpty ?? false)
                ? r.albumId == cur.albumId
                : (r.albumId?.isEmpty ?? true) &&
                    r.album == albumName &&
                    r.collection == cur.collection)
              r,
        ];
        unawaited(RewampDb.materializeAlbumTracks(
          albumName,
          own,
          albumId: cur.albumId,
        ).catchError((_) {}));
      }
    } catch (_) {}
    // Warm the next real download while this first track plays (this path uses
    // downloadAndPlay directly, not _playAt, so prefetch here too).
    _prefetchNextDownload();
  }

  /// Replaces the queue with local [tracks] and starts playback at [startIndex].
  /// The album the CURRENT local queue belongs to, when any of its rows knows
  /// it. Album identity is a property of the queue, not of each row: rows born
  /// of a playlist entry carry no album id (the snapshot has none), so a
  /// multi-file album replayed from the recents had the album link on the one
  /// track that happened to know, and an inert label on every other. Also
  /// filled in from the player once a backfill resolves it (see
  /// PlayerController._backfillIdentity), so the rest of the queue benefits
  /// from the single lookup the first track paid for.
  String? _queueAlbumId;

  /// Le NOM de l'album que [_queueAlbumId] désigne.
  ///
  /// ⚠️ Sans lui, l'emprunt était gardé par « la piste porte UN nom d'album »
  /// (migration 48) — ce qui vérifie qu'elle appartient à un album, jamais
  /// qu'elle appartient à CELUI-LÀ. Une piste ayant son propre album mais pas
  /// encore d'uuid recevait donc l'uuid d'un album étranger, et cet id ne fait
  /// pas que mal étiqueter: il DÉCIDE OÙ LE FICHIER EST TÉLÉCHARGÉ. Mesuré sur
  /// la base réelle: 13 lignes partageant un `album_id` qui n'est pas le leur.
  ///
  /// Le nom ne sert qu'à VÉRIFIER la cohérence — l'identité reste l'uuid, deux
  /// albums pouvant porter le même nom.
  String? _queueAlbumName;

  /// L'uuid d'album de la file, mais seulement s'il décrit bien [metaAlbum].
  ///
  /// Rend null dès que les deux ne s'accordent pas: un album de file qui
  /// survit à la piste qui l'a posé ne doit rien estampiller.
  String? _queueAlbumIdFor(String? metaAlbum) {
    final name = (metaAlbum ?? '').trim();
    if (name.isEmpty) return null;                 // pas de nom, pas d'identité
    final own = (_queueAlbumName ?? '').trim();
    if (own.isEmpty) return null;
    return own.toLowerCase() == name.toLowerCase() ? _queueAlbumId : null;
  }

  Future<void> _startLocalTrackQueue(
    BuildContext ctx,
    List<TrackRecord> tracks, {
    int? startIndex,
  }) async {
    if (tracks.isEmpty) return;
    // Même règle que _startAlbumQueue (withQueuePlacement).
    final placement = takeQueuePlacement();
    if (placement != null && (_queue.isNotEmpty || _controller.hasFile)) {
      await _onLocalQueueAdd(tracks, atEnd: placement);
      return;
    }
    // Réglages → Lecture: écarter les sous-chansons trop courtes. AVANT le
    // plafond, qui raisonne sur la liste qu'on va réellement enfiler.
    (tracks, startIndex) = filterQueueSubsongs(tracks, startIndex,
        minMs: minSubsongMs,
        fileKey: (t) => t.filePath,
        durationMs: (t) =>
            t.durationS == null ? null : (t.durationS! * 1000).round());
    // Même plafond que _startAlbumQueue, mêmes règles (fenêtre autour de la
    // piste demandée, plafonnement annoncé).
    if (tracks.length > kQueueLimit) {
      final si = (startIndex ?? 0).clamp(0, tracks.length - 1);
      final from = math.min(si, tracks.length - kQueueLimit);
      tracks = tracks.sublist(from, from + kQueueLimit);
      if (startIndex != null) startIndex = si - from;
      if (mounted) {
        AppSnack.show(context, context.l10n.queueLimitReached(kQueueLimit),
            duration: const Duration(seconds: 4));
      }
    }
    _exitRadio();
    _exitStation();
    // La paire vient de la MÊME piste: un id pris chez l'une et un nom chez
    // l'autre décrirait un album qui n'existe pas.
    final withAlbum = tracks
        .where((t) => (t.albumId ?? '').isNotEmpty)
        .firstOrNull;
    _queueAlbumId   = withAlbum?.albumId;
    _queueAlbumName = withAlbum?.metaAlbum;
    // TODO: reconstruct a container SearchResult from the local tracks so the
    // subsong link works on recent-album replay too; null for now (no link).
    _playingContainer = null;
    var idx = (startIndex ?? 0).clamp(0, tracks.length - 1);
    _queue
      ..clear()
      ..addAll([for (final t in tracks) _LocalItem(t, _seq())]);
    _prefetchFailed.clear();
    _prefetchDone.clear();
    _queueIdx = idx;
    // Fresh "play all" with shuffle ON → first track random too (see
    // _startAlbumQueue); a tapped track stays first.
    if (_shuffleEnabled) {
      if (startIndex == null) {
        _queue.shuffle();
        _queueIdx = 0;
      } else {
        _shuffleQueue();
      }
    }
    idx = _queueIdx;
    _syncControllerQueue();
    _refreshQueueNav();
    await _playAt(idx);
  }

  // ── Data management callbacks ────────────────────────────────────────────────

  void _onDatabaseReset() {
    _exitStation();
    _controller.stop();
    _queue.clear();
    _queueIdx = -1;
    _controller.clearQueue();
    _controller.loadHistory();
    // resetDatabase() cleared the sync cursors (the device holds nothing any
    // more, so no cursor is true); pull straight away rather than wait for the
    // next poll — the point of the reset is to start again from the account,
    // and an empty library in the meantime reads as data loss.
    // syncNow, NOT kick: kick() is throttled out when a run succeeded in the
    // last minute and the outbox is empty, which is exactly the state a reset
    // leaves behind. It never throws.
    unawaited(SyncService.instance.syncNow());
  }

  /// Every download is about to be deleted. Treated as ONE album directory —
  /// `handleDeletedAlbum` already stops playback when the playing file lives
  /// under it, drops every queue entry that plays from it, lets the next
  /// survivor start, and TEARS DOWN the player when there is none.
  ///
  /// That teardown is what the old code missed: it stopped and cleared the
  /// queue but never cleared `filePath` nor called `playerUiCloser`, so the
  /// mini player went on showing a track whose file had just been erased. A
  /// LOCAL file keeps playing — it does not live under `online/`, which is the
  /// whole point of testing the directory rather than the source column.
  Future<void> _onOnlineLibraryDeleting() async {
    await _controller.handleDeletedAlbum(await RewampDb.onlineLibraryDir());
    if (!mounted) return;
    _refreshQueueNav();
  }

  /// Does [it] play FROM the file [path]? Not "is it that track" — one file
  /// backs many entries (every subsong of a .sid/.nsf/.kss, every member of an
  /// .rsn), and deleting the file kills them all. Candidates are tried cheapest
  /// first; the DB row is authoritative (written at play time, it holds the
  /// REAL path: the .rsn, not the per-track ".spc" that never exists on disk).
  Future<bool> _entryPlaysFrom(_QueueItem it, String path,
      {bool asPrefix = false}) async {
    // A deleted ALBUM is a directory: match everything under it.
    bool hit(String? candidate) {
      if (candidate == null) return false;
      if (!asPrefix) return candidate == path;
      final sep = Platform.pathSeparator;
      return candidate == path ||
          candidate.startsWith(path.endsWith(sep) ? path : '$path$sep');
    }

    switch (it) {
      case _LocalItem(:final track):
        return hit(track.filePath);
      case _OnlineItem(:final result):
        if (hit(result.localPath)) return true;
        try {
          if (hit(await RewampDb.localPath(result))) return true;
        } catch (_) {}
        if (collectionIsAlbumGrain(result.collection.toLowerCase())) {
          try {
            if (hit(await RewampDb.rsnLocalPath(result))) return true;
          } catch (_) {}
        }
        try {
          final rec = await LocalDb.instance.getTrackByOnlineId(result.songId,
              filename: result.filename);
          if (rec != null && hit(rec.filePath)) return true;
        } catch (_) {}
        return false;
    }
  }

  /// A downloaded FILE was deleted — drop every queue entry that plays from it,
  /// not just the one the user tapped: a .sid/.nsf/.rsn backs one entry PER
  /// SUBSONG. Without this the dead entries linger and, tapped, re-resolve to a
  /// surviving sibling and play the WRONG track. Returns true when the deleted
  /// file was playing and the next queue entry took over.
  ///
  /// Must run BEFORE the file's DB rows are deleted (they resolve the entries).
  Future<bool> _onTrackDeleted(String path,
      {bool asPrefix = false, bool resume = true}) async {
    if (_queue.isEmpty) return false;
    // The entry that is PLAYING is also matched on the controller's own file
    // path — the cheapest and most reliable identity we have for it.
    final playingPath = _controller.filePath;
    final snapshot = List<_QueueItem>.of(_queue);
    int removedBefore = 0;
    bool removedCurrent = false;
    final kept = <_QueueItem>[];
    for (int i = 0; i < snapshot.length; i++) {
      final it = snapshot[i];
      final hit = (i == _queueIdx && playingPath == path) ||
          await _entryPlaysFrom(it, path, asPrefix: asPrefix);
      if (hit) {
        if (i < _queueIdx) removedBefore++;
        if (i == _queueIdx) removedCurrent = true;
        continue;   // drop
      }
      kept.add(it);
    }
    if (kept.length == snapshot.length) return false;   // nothing matched
    if (!mounted) return false;
    // Slot the next surviving track shifted into — out of range when nothing
    // in the queue outlived the deleted file.
    final nextIdx = _queueIdx - removedBefore;
    setState(() {
      _queue..clear()..addAll(kept);
      _queueIdx -= removedBefore;
      if (removedCurrent) {
        if (_queue.isEmpty) {
          _queueIdx = -1;
        } else {
          _queueIdx = _queueIdx.clamp(0, _queue.length - 1);
        }
      }
    });
    _syncControllerQueue();
    _refreshQueueNav();
    // L'entrée en cours vient de partir. Ce qui prend sa place ne se met à
    // jouer QUE si on jouait déjà: supprimer un fichier pendant une pause ne
    // demande pas à entendre le suivant, et ça s'entendait — effacer un dossier
    // importé relançait le son. À l'arrêt on se contente d'ARMER la place
    // libérée, comme la file restaurée au lancement.
    //
    // Rien derrière → « pas de reprise », et l'appelant replie le lecteur.
    if (removedCurrent && nextIdx >= 0 && nextIdx < _queue.length) {
      if (resume) {
        _playAt(nextIdx);
      } else {
        unawaited(_primeQueueEntry(_queue[nextIdx]));
      }
      return true;
    }
    return false;
  }

  // ── SID metadata enrichment ──────────────────────────────────────────────────

  /// Called (fire-and-forget) after loading a local SID file.
  /// Computes HVSC MD5, checks local cache, fetches from server if needed,
  /// then updates DB tracks + live controller for the currently playing subsong.
  /// Union of two artist strings (comma/semicolon/&-separated), de-duplicated
  /// case-insensitively, order-preserving (existing first). Returns null only
  /// when both are empty.
  static String? _mergeArtists(String? existing, String? incoming) {
    List<String> split(String? s) => (s ?? '')
        .split(RegExp(r'\s*[,;]\s*|\s*&\s*'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && e.toLowerCase() != 'null')
        .toList();
    final out  = <String>[];
    final seen = <String>{};
    for (final name in [...split(existing), ...split(incoming)]) {
      final k = name.toLowerCase();
      if (seen.add(k)) out.add(name);
    }
    return out.isEmpty ? null : out.join(', ');
  }

  Future<void> _applyLocalSidMeta(String filePath) async {
    try {
      final md5 = _controller.audio.sidMd5(filePath);
      if (md5.isEmpty) return;

      // Check local cache.
      List<SidSubsongCache>? cached =
          await LocalDb.instance.getSidInfoCache(md5);

      // A week-old entry is asked again: the server's STIL data moves (a
      // block linked to a file after we cached it), and a cache that never
      // expired kept the old answer for good. A refresh that FAILS keeps what
      // we have — offline is not « the server has nothing ».
      final at = cached == null
          ? null
          : await LocalDb.instance.sidInfoCacheFetchedAt(md5);
      final stale = at != null &&
          DateTime.now().difference(at) > const Duration(days: 7);
      if (cached == null || stale) {
        final info = await RewampDb.getSidInfo(md5);
        if (info == null && cached != null) {
          // keep the stale entry
        } else if (info != null) {
          final subsongs = info.subsongs
              .map((s) => SidSubsongCache(
                    idx: s.idx,
                    lengthMs: s.lengthMs,
                    stilName: s.name,
                    stilAuthor: s.author,
                    stilTitle: s.title,
                    stilArtist: s.artist,
                    stilComment: s.comment,
                    stilCovers: s.covers,
                  ))
              .toList();
          // Le bloc STIL de l'ENTRÉE part au cache avec la liste: sans lui,
          // le COMMENT du fichier — l'histoire que Rob Hubbard raconte sur
          // « Commando » — n'atteignait jamais le panneau ⓘ, alors que le
          // serveur le rend.
          final g = info.stilGlobal;
          await LocalDb.instance.upsertSidInfoCache(md5, subsongs,
              global: g == null
                  ? null
                  : SidSubsongCache(
                      idx: 0,
                      stilName:    g.name,
                      stilAuthor:  g.author,
                      stilTitle:   g.title,
                      stilArtist:  g.artist,
                      stilComment: g.comment,
                      stilCovers:  g.covers,
                    ));
          cached = subsongs;
        } else {
          // Server returned nothing — cache empty sentinel so we don't retry
          // on every play.
          await LocalDb.instance.upsertSidInfoCache(md5, const []);
          cached = const [];
        }
      }

      if (cached.isEmpty) return;

      // Durée + NOM du sous-chant. Le titre vient de STIL NAME et l'artiste de
      // STIL AUTHOR — surtout PAS de TITLE/ARTIST, qui nomment l'œuvre reprise
      // (voir SidSubsongInfo). Null laisse en place le nom déjà calculé
      // (« NOM (n) »), que STIL ne nomme pas: c'est le cas des 13 autres
      // sous-chants de « One Man and His Droid ».
      for (final sub in cached) {
        final durS = sub.lengthMs != null ? sub.lengthMs! / 1000.0 : null;
        await LocalDb.instance.updateSidTrackMeta(
          filePath: filePath,
          subsongIdx: sub.idx - 1, // DB uses 0-based
          durationS: durS,
          title: sub.stilName,
          artist: sub.stilAuthor,
          // Défait le résidu d'avant la migration 60 — voir updateSidTrackMeta.
          coverArtist: sub.stilArtist,
        );
      }

      // Titres STIL dans le panneau de file — par FICHIER et par SOUS-CHANSON,
      // jamais par position: la file peut être un mélange de morceaux sans
      // rapport (rail « Vos tendances »), où l'entrée 0 n'a rien à voir avec la
      // sous-chanson 0 de ce fichier-ci.
      final queueUpdates = <int, String>{};
      for (final sub in cached) {
        if (sub.stilName != null && sub.stilName!.isNotEmpty) {
          queueUpdates[sub.idx - 1] = sub.stilName!;   // 1-based → 0-based
        }
      }
      if (queueUpdates.isNotEmpty) {
        _controller.updateQueueEntries(filePath, queueUpdates);
      }

      // Apply to the live controller if still playing this file. ⚠️ AFTER its
      // load: the decoder opens off the UI thread, and a cache hit lands here
      // before `filePath` names this file — the songlength was dropped and
      // the player showed the DEFAULT length (« Valleys of Europe »: 2:30
      // instead of 3:53).
      await _controller.loadSettled;
      if (_controller.filePath == filePath) {
        final playingIdx = _controller.subsongIdx;
        final thisSub =
            cached.where((s) => s.idx - 1 == playingIdx).firstOrNull;
        if (thisSub != null) {
          if (thisSub.lengthMs != null) {
            _controller.setKnownDuration(thisSub.lengthMs! / 1000.0);
          }
          // Merge the STIL credit with the artist we already have (from the
          // search result / file) rather than replacing it — the per-subsong
          // STIL entry often names only the arranger and would otherwise drop
          // the composer (e.g. "Rob Hubbard").
          _controller.updateTrackLabel(
            title: thisSub.stilName,
            artist:
                _mergeArtists(_controller.currentArtist, thisSub.stilAuthor),
          );
        }
      }
    } catch (e) {
      debugPrint('[SID meta] error: $e');
    }
  }

  // ────────────────────────────────────────────────────────────────────────────

  Widget _buildMiniPlayer(bool isDesktop) => MiniPlayer(
        key: _miniPlayerKey,
        controller: _controller,
        onTap: _openFullPlayer,
        playerOpenController: _playerCtrl,
        onDragOpenBegin: _onPlayerDragBegin,
        onDragOpenEnd: _onPlayerDragEnd,
        isSidebar: isDesktop,
        queueActive: isDesktop && _showSidebarQueue,
        onToggleQueue: isDesktop
            ? () => setState(() => _showSidebarQueue = !_showSidebarQueue)
            : null,
      );

  /// Phone bottom chrome: mini player above the nav bar (two lines),
  /// collapsing onto ONE line once the user scrolls (see [_chromeCtrl]): the
  /// nav slab shrinks to a square pill holding the selected icon, left-aligned,
  /// and the mini player drops level with it on the remaining width — the two
  /// slabs stay disjoint, Apple-Music-style. Tapping the pill expands back.
  Widget _phoneChrome(BuildContext context, ColorScheme cs,
      List<NavigationDestination> barDestinations) {
    // Filled variants, aligned with barDestinations' selectedIcons.
    // L'icône de la pastille condensée: celle de l'onglet courant quand il est
    // dans la barre, sinon le « Plus » — la barre étant désormais un RÉGLAGE,
    // une liste figée y aurait montré l'icône d'un autre onglet.
    final navIcons = [
      for (final t in _barTabs) t.selectedIcon,
      Icons.more_horiz,
    ];
    return AnimatedBuilder(
      // Le contrôleur aussi: l'apparition du mini-lecteur (premier fichier
      // chargé) doit reconstruire la géométrie — l'animation seule ne tique
      // pas à ce moment-là, et la dalle restait invisible jusqu'au premier
      // scroll. Son flux d'ÉTAT seulement: la position n'y joue aucun rôle, et
      // la coquille se reconstruisait sinon à chaque tick de lecture (250 ms).
      animation: Listenable.merge([_chromeT, _controller.stateChanges]),
      builder: (context, _) {
        final hasMini = _controller.hasFile;
        // The mini player can disappear (stop, delete) while condensed —
        // geometry falls back to two-line at once, the flag follows.
        final t = hasMini ? _chromeT.value : 0.0;
        if (!hasMini && _chromeCondensed) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _setChromeCondensed(false));
        }
        // Le chrome téléphone vit un peu plus BAS, dans la safe area (moitié
        // de la marge), dans les DEUX modes — comme Apple Music — et garde la
        // MÊME largeur effective dans les deux. Translation (pas layout): la
        // place rendue au contenu est déjà gérée par l'inset animé.
        final dip = MediaQuery.of(context).padding.bottom * 0.5;
        return Transform.translate(
          offset: Offset(0, dip),
          child: LayoutBuilder(builder: (context, cons) {
          final w = cons.maxWidth;
          final navW = ui.lerpDouble(w, _kNavBarHeight, t)!;
          final regionH = _kNavBarHeight +
              (hasMini ? (1 - t) * (_kMiniPlayerHeight + _kGlassGap) : 0.0);
          final miniLeft = ui.lerpDouble(0, _kNavBarHeight + _kGlassGap, t)!;
          final miniBottom = ui.lerpDouble(_kNavBarHeight + _kGlassGap, 0, t)!;
          return SizedBox(
            height: regionH,
            width: w,
            child: Stack(clipBehavior: Clip.none, children: [
              // Mini player — carried up with the opening player (follow),
              // and dropped level with the nav pill when condensed.
              if (hasMini)
                Positioned(
                  left: miniLeft,
                  right: 0,
                  bottom: miniBottom,
                  height: _kMiniPlayerHeight,
                  child: AnimatedBuilder(
                    animation: _playerCtrl,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, _miniPlayerFollow()),
                      child: child,
                    ),
                    child: _buildMiniPlayer(false),
                  ),
                ),
              // Nav slab. Hauteur FIXÉE ici: c'est la boîte qui décide, pas
              // la barre (dans le slot du Scaffold, sa SafeArea interne
              // ajoutait la marge du bas à sa hauteur). La barre est POUSSÉE
              // hors de l'écran par le lecteur qui s'ouvre (_navBarPush).
              Positioned(
                left: 0,
                bottom: 0,
                width: navW,
                height: _kNavBarHeight,
                child: AnimatedBuilder(
                  animation: _playerCtrl,
                  // Deux directions de chasse selon le mode: en 2 lignes le
                  // lecteur pousse la barre vers le BAS (beat 2, étalé); en
                  // 1 ligne la pastille part vers la GAUCHE. Sa course suit
                  // la valeur BRUTE de l'animation — progressive sur TOUTE
                  // l'ouverture, et démarrant à 0 pour être visible avant que
                  // le lecteur pleine largeur ne la recouvre (le beat 2, lui,
                  // commence après coup, donc caché ici).
                  builder: (context, child) => Transform.translate(
                    offset: Offset(
                      -t * _playerCtrl.value * (navW + _kGlassInset),
                      (1 - t) * _navBarPush(context),
                    ),
                    child: child,
                  ),
                  child: GlassChrome(
                    borderRadius: BorderRadius.circular(26),
                    child: Stack(fit: StackFit.expand, children: [
                      // Full bar — kept at FULL width inside an OverflowBox
                      // so the shrinking slab CLIPS it instead of squeezing
                      // five destinations into 52 px; faded out over the
                      // first half of the collapse.
                      IgnorePointer(
                        ignoring: t > 0.05,
                        child: Opacity(
                          opacity: (1 - t * 2.2).clamp(0.0, 1.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(26),
                            child: OverflowBox(
                              minWidth: w,
                              maxWidth: w,
                              alignment: AlignmentDirectional.centerStart,
                              // Toutes les marges système remises à zéro pour
                              // ce sous-arbre, pas seulement `padding`: la
                              // SafeArea interne de la NavigationBar les
                              // mangeait dans nos 52 px et les icônes
                              // disparaissaient sur iPhone.
                              child: MediaQuery(
                                data: MediaQuery.of(context).copyWith(
                                  padding: EdgeInsets.zero,
                                  viewPadding: EdgeInsets.zero,
                                  viewInsets: EdgeInsets.zero,
                                ),
                                child: NavigationBarTheme(
                                  // La pastille M3 par défaut (stadium 64×32)
                                  // sort ÉCRASÉE dans nos 52 px — coins
                                  // carrés-arrondis à la place, et icônes
                                  // montées à 26 (24 par défaut).
                                  // Icônes à 34 (24 par défaut M3): ça tient
                                  // dans les 52 px de la barre avec le padding
                                  // de 6 du carré de sélection (34+12 = 46).
                                  data:
                                      NavigationBarTheme.of(context).copyWith(
                                    // L'indicateur natif est ÉTEINT (sa taille
                                    // 64×32 n'est pas thémable) — le
                                    // surlignage carré vit dans selectedIcon.
                                    indicatorColor: Colors.transparent,
                                    // Le voile hover/pressed est dessiné à la
                                    // TAILLE de l'indicateur natif — éteint
                                    // aussi.
                                    overlayColor: const WidgetStatePropertyAll(
                                        Colors.transparent),
                                    // Couleurs des défauts M3 reprises à la
                                    // main : fournir un iconTheme REMPLACE
                                    // celui des défauts, teintes comprises.
                                    iconTheme: WidgetStateProperty.resolveWith(
                                      (states) => IconThemeData(
                                        size: 34,
                                        // Selected glyph carries the brand
                                        // tint — the square keeps its theme
                                        // colour.
                                        color: states
                                                .contains(WidgetState.selected)
                                            ? _kBrandPink
                                            : cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  child: NavigationBar(
                                    height: _kNavBarHeight,
                                    labelBehavior:
                                        NavigationDestinationLabelBehavior
                                            .alwaysHide,
                                    backgroundColor: Colors.transparent,
                                    surfaceTintColor: Colors.transparent,
                                    elevation: 0,
                                    shadowColor: Colors.transparent,
                                    // Les onglets hors barre partagent « Plus ».
                                    selectedIndex: _barSelectedIndex,
                                    onDestinationSelected: _onBarSelected,
                                    destinations: barDestinations,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Condensed pill — the selected tab's icon; tapping it
                      // restores the two-line layout.
                      IgnorePointer(
                        ignoring: t < 0.95,
                        child: Opacity(
                          opacity: ((t - 0.55) / 0.45).clamp(0.0, 1.0),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(26),
                            onTap: () => _setChromeCondensed(false),
                            child: Center(
                              child: Icon(
                                navIcons[_barSelectedIndex],
                                size: 34,
                                color: _kBrandPink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
          );
          }),
        );
      },
    );
  }

  // La barre du bas est PILOTÉE PAR LE RÉGLAGE d'ordre (shell_tabs.dart): les
  // quatre premiers onglets y sont, le reste vit sous « Plus ». Rien n'est plus
  // codé en dur ici — un onglet ajouté ou déplacé n'a que l'ordre à changer.
  List<ShellTab> get _phoneOrder => UserSettings.instance.phoneTabOrder;
  List<ShellTab> get _barTabs => splitPhoneTabs(_phoneOrder).$1;
  List<ShellTab> get _overflowTabs => splitPhoneTabs(_phoneOrder).$2;

  /// L'emplacement SÉLECTIONNÉ dans la barre: la position de l'onglet courant
  /// quand il y est, sinon le « Plus » (dernier emplacement).
  int get _barSelectedIndex {
    final at = _barTabs.indexWhere((t) => t.index == _index);
    return at < 0 ? kPhoneBarSlots : at;
  }

  /// Slot 0..3 = un onglet; le dernier n'est pas un onglet mais l'ouverture du
  /// reste (une barre de téléphone ne tient pas sept destinations).
  void _onBarSelected(int i) {
    if (i < _barTabs.length) {
      _onTabSelected(_barTabs[i].index);
    } else {
      _showMoreMenu();
    }
  }

  void _showMoreMenu() {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in _overflowTabs)
              ListTile(
                leading: Icon(
                    _index == t.index ? t.selectedIcon : t.icon),
                title: Text(t.label(l10n)),
                selected: _index == t.index,
                onTap: () {
                  Navigator.pop(ctx);
                  _onTabSelected(t.index);
                },
              ),
            // Download queue — live counter, pause/resume/edit inside.
            ListenableBuilder(
              listenable: Listenable.merge(
                  [DownloadManager.instance, RewampDb.downloadStatus]),
              builder: (context, _) {
                final n = downloadActivityCount();
                return ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: Text(l10n.downloadsTitle),
                  trailing: n > 0
                      ? Badge.count(count: n)
                      : (DownloadManager.instance.paused
                          ? const Icon(Icons.pause, size: 18)
                          : null),
                  onTap: () {
                    Navigator.pop(ctx);
                    // Root navigator: a management screen over the whole
                    // shell, same as the modal screens.
                    _openDownloads();
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Index de la ligne « Téléchargements » du rail: la dernière, après les six
  /// vrais onglets. Elle ne se SÉLECTIONNE pas — elle pousse un écran.
  // Après le dernier onglet: le rail porte une destination de PLUS que les
  // onglets (Téléchargements pousse un écran, la sélection n'y va jamais).
  static final _kDownloadsRailIndex = ShellTab.values.length;

  /// L'écran Téléchargements poussé par le rail, la feuille « Plus » ou ⌘9 —
  /// gardé pour que le raccourci le REFERME au second appui.
  Route<void>? _downloadsRoute;

  void _openDownloads() {
    final route = MaterialPageRoute<void>(
        builder: (_) => const DownloadQueueScreen());
    _downloadsRoute = route;
    Navigator.of(context, rootNavigator: true).push(route);
  }

  void _toggleDownloads() {
    final r = _downloadsRoute;
    if (r != null && r.isActive) {
      r.navigator?.removeRoute(r);
      _downloadsRoute = null;
      return;
    }
    if (_playerOpen) _closePlayerOverlay();
    _openDownloads();
  }

  void _onTabSelected(int i) {
    if (i == _kDownloadsRailIndex) {
      _openDownloads();
      return;
    }
    _setChromeCondensed(false);
    if (i == _index) {
      // Already on this tab → pop to its root
      _navKeys[i].currentState?.popUntil((route) => route.isFirst);
      // Re-selecting the search tab also resets every search criterion.
      if (i == ShellTab.search.index) _searchResetTick.value++;
      // Re-tapping home is the manual refresh gesture (there's no pull-to-
      // refresh: the home scroll view is a full-bleed shader-masked stack).
      if (i == ShellTab.home.index) HomeRefresh.instance.refresh(force: true);
    } else {
      setState(() => _index = i);
      // Coming back to home: refetch if the data has gone stale.
      if (i == ShellTab.home.index) HomeRefresh.instance.refresh();
    }
  }

  /// The currently-playing item as a container SearchResult (subsongIdx 0) when
  /// it's a single-file multi-subsong container, else null. Used to offer the
  /// "subsongs" link in the player instead of an album link.
  String? _containerProbePath;
  int     _containerProbeCount = 0;

  SearchResult? _currentContainerResult() {
    if (_playingContainer != null) return _playingContainer;
    // Fallback for play paths that don't set _playingContainer (e.g. a direct
    // search tap → downloadAndPlay): decide from the actual file. If it has
    // more than one subsong, synthesize a container result pointing at the
    // already-downloaded local file (localPath → ContainerSubsongScreen probes
    // it directly; songId lets each subsong resolve its cached track for play).
    final fp       = _controller.filePath;
    final onlineId = _controller.currentOnlineId;
    // ⚠️ PAS d'`onlineId` requis: un fichier PUREMENT LOCAL a lui aussi des
    // sous-chansons, et l'écran de conteneur les gère (songId vide = conteneur
    // local, `_openSubsongList` clefe alors sur le chemin). Exiger un id
    // privait tout SID/NSF/module local du lien « sous-chansons » — et avec
    // lui du NOM DU FICHIER dans le lecteur, qui vient de là.
    if (fp == null) return null;
    // The native probe cannot count UADE subsongs — only the songdb knows —
    // so it answers 1 for every Amiga module and the subsong link never
    // appeared on a TFMX/AHX file. Fall back to what the songdb already told
    // us for this exact file (resolved on every UADE load, for the durations),
    // NOT to a fresh lookup: this getter is synchronous.
    // ⚠️ MÉMORISÉ par fichier: ce getter est appelé pendant la CONSTRUCTION
    // du lecteur (player_screen), donc à chaque rafraîchissement — et la
    // sonde est synchrone, prend le verrou de chargement natif et, pour un
    // `.rsn`, décompresse l'archive RAR. Un chargement qui démarrait pendant
    // ce temps échouait en BUSY (rapporté « decode refused », v1.0 iOS).
    if (_containerProbePath != fp) {
      _containerProbePath  = fp;
      _containerProbeCount = _controller.audio.probeSubsongCount(fp);
    }
    var count = _containerProbeCount;
    if (count <= 1 && UadeInfoService.isUadePath(fp)) {
      final playable =
          UadeInfoService.instance.cachedForPath(fp)?.playableSubsongs;
      if (playable != null && playable.length > 1) count = playable.length;
    }
    if (count <= 1) return null;
    final artist = _controller.currentArtist;
    return SearchResult(
      // '' = conteneur purement local, la convention que lisent
      // `_openSubsongList` et ContainerSubsongScreen.
      songId:       onlineId ?? '',
      // Container-level name, NOT _controller.fileName (which is the CURRENT
      // subsong's title after STIL merge) — otherwise the subsong list would
      // fall back to that one name for every row. Per-subsong titles still
      // come from STIL (get_sid_info) when available.
      collection:   _controller.currentCollectionSlug ?? '',
      // displayName, not basenameWithoutExtension: an Amiga name carries its
      // FORMAT before the dot ("mdat.monkey island"), so the latter answers
      // "mdat".
      title:        UadeInfoService.displayName(fp),
      filename:     p.basename(fp),
      album:        _controller.currentAlbum,
      formatExt:    _controller.currentFormatExt ?? _pathExt(fp),
      downloadUrl:  null,
      fileSize:     0,
      year:         null,
      artistNames:  (artist != null && artist.isNotEmpty) ? [artist] : const [],
      totalCount:   0,
      platform:     _controller.currentPlatformName,
      artworkUrl:   _controller.artworkUrl,
      subsongCount: count,
      localPath:    fp,
    );
  }

  /// THE way this shell pushes a screen. Two rules live here rather than in
  /// each of the six call sites that used to copy them:
  ///
  /// 1. **No duplicate on top.** Opening the album of the track you are
  ///    listening to, from the album screen you already reached that way,
  ///    stacked a second identical screen — so "back" walked through the same
  ///    album twice. When [name] matches the route already on top, the push is
  ///    skipped (the player has already closed itself, which is what the tap
  ///    was for).
  /// 2. **The player comes back only if nothing touched it.** [_playerIntentSeq]
  ///    is captured now and re-checked on the way back.
  void _pushOnTab(String name, WidgetBuilder builder) {
    final nav = _navKeys[_index].currentState;
    if (nav == null) return;
    // Already the screen on top: the tap was "go there", and we are there.
    if (_navStacks[_index].isNotEmpty && _navStacks[_index].last == name) {
      return;
    }

    // Captured AFTER the player closed itself (a chip inside the player
    // dismisses first, and the overlay stays mounted while it animates shut,
    // so `_playerOpen` is still true here — that is the signal that the push
    // came FROM the player and the trip should end back in it).
    final wasOpen = _playerOpen;
    final token = _playerIntentSeq;
    nav.push(MaterialPageRoute(
      settings: RouteSettings(name: name),
      builder: builder,
    )).then((_) {
      if (!mounted || !wasOpen) return;
      if (token != _playerIntentSeq) return;   // expired: the user moved on
      _openFullPlayer();
    });
  }

  /// L'écran d'ALBUM, sur l'onglet courant. Extrait d'une lambda pour que la
  /// feuille de choix puisse l'atteindre elle aussi ([globalOnNavigateAlbum]):
  /// « Voir l'album » n'a pas à être recodé dans chaque liste.
  void _pushAlbumScreen(String albumName,
      {String? collection, String? platform, String? artworkUrl,
       String? albumId}) {
    _pushOnTab('album:${albumId ?? albumName}', (ctx) => AlbumDetailScreen(
        albumName:       albumName,
        albumId:         albumId,
        platformName:    platform,
        collectionSlug:  collection,
        artworkUrl:      artworkUrl,
        onTap:           (c, r) => _downloadAndPlayOnline(c, r),
        onPlayAlbum:     _startAlbumQueue,
        onPlayLocalAlbum: _startLocalTrackQueue,
        onQueueAdd:      _onQueueAdd,
        onAlbumQueueAdd: _onAlbumQueueAdd,
        onArtistTap:     (name) => Navigator.of(ctx).push(MaterialPageRoute(
          builder: (_) => ArtistResultsScreen(
            artistName:      name,
            onTap:           (c, r) => _downloadAndPlayOnline(c, r),
            onPlayAlbum:     _startAlbumQueue,
            onQueueAdd:      _onQueueAdd,
            onAlbumQueueAdd: _onAlbumQueueAdd,
            onNavigateTag:   _pushTagSearch,
          ),
        )),
    ));
  }

  /// La liste des sous-chansons d'une ligne LOCALE (rails d'accueil, stats,
  /// bibliothèque): on fabrique le conteneur ICI, où vit déjà la règle
  /// d'identité — `songId` VIDE veut dire « conteneur purement local », la
  /// convention que lisent `_openSubsongList` et ContainerSubsongScreen.
  ///
  /// ⚠️ `localPath` est ce qui compte: l'écran SONDE le fichier. Et le titre
  /// passe par `UadeInfoService.displayName`, pas par un basename sans
  /// extension — un nom Amiga porte son FORMAT avant le point
  /// (« mdat.monkey island »), dont le second rendrait « mdat ».
  void _openSubsongListForTrack(TrackRecord t) {
    if (t.filePath.isEmpty) return;
    _openSubsongList(SearchResult(
      songId:       t.onlineId ?? '',
      collection:   t.collectionSlug ?? '',
      title:        UadeInfoService.displayName(t.filePath),
      filename:     p.basename(t.filePath),
      album:        t.metaAlbum,
      albumId:      t.albumId,
      formatExt:    t.formatExt ?? '',
      downloadUrl:  null,
      fileSize:     0,
      year:         t.year,
      artistNames:  [if (t.artist != null && t.artist!.isNotEmpty) t.artist!],
      totalCount:   -1,
      platform:     t.platformName,
      artworkUrl:   t.artworkUrl,
      subsongCount: t.subsongCount,
      localPath:    t.filePath,
    ));
  }

  void _openSubsongList(SearchResult container) {
    // L'origine manque souvent au conteneur: une relance depuis « écoutés
    // récemment » rebâtit la file depuis des lignes `tracks` dont toutes ne
    // portent pas `collection_slug` (il n'est écrit que quand on le connaît),
    // et le lecteur en tire son conteneur — « Gunship 2000 » arrivait sans
    // « sc68 », par le rail comme par le nom du fichier dans le lecteur. Le
    // chemin sur disque la porte toujours pour un téléchargement (même source
    // que le contexte d'album du lecteur); comblée ICI, l'entonnoir de tous
    // les accès à l'écran.
    final lp = container.localPath ??
        (identical(container, _playingContainer) ? _controller.filePath : null);
    if (lp != null && (container.collection.isEmpty ||
        (container.platform?.isEmpty ?? true))) {
      final (col, plat) = _albumContextFromPath(lp, container.formatExt);
      container = container.copyWith(
        collection: container.collection.isEmpty ? col : null,
        platform: (container.platform?.isEmpty ?? true) ? plat : null,
      );
    }
    _pushOnTab(
      // songId is non-null but empty for a purely local container.
      'subsongs:${container.songId.isNotEmpty ? container.songId : (container.localPath ?? container.title ?? '')}',
      (_) => ContainerSubsongScreen(
        result:      container,
        onTap:       (c, r) => _downloadAndPlayOnline(c, r),
        onPlayAll:   _startAlbumQueue,
        onArtistTap: (name) => _navKeys[_index].currentState?.push(
          MaterialPageRoute(
            builder: (_) => ArtistResultsScreen(
              artistName:      name,
              onTap:           (c, r) => _downloadAndPlayOnline(c, r),
              onPlayAlbum:     _startAlbumQueue,
              onQueueAdd:      _onQueueAdd,
              onAlbumQueueAdd: _onAlbumQueueAdd,
              onNavigateTag:   _pushTagSearch,
            ),
          ),
        ),
      ),
    );
  }

  /// Cross-entity search scoped to one tag (songs + artists + albums), pushed
  /// on the current tab's navigator. Shared by the player track-info sheet and
  /// the artist-header tag chips.
  /// Écran d'artiste sur l'onglet ACTIF (lecteur restauré au retour).
  void _pushArtistScreen(String artistName,
      {String? collection, String? artistId}) {
    _pushOnTab('artist:${artistId ?? artistName}', (_) => ArtistResultsScreen(
      artistName:      artistName,
      artistId:        artistId,
      collection:      collection,
      onTap:           (ctx, r) => _downloadAndPlayOnline(ctx, r),
      onPlayAlbum:     _startAlbumQueue,
      onQueueAdd:      _onQueueAdd,
      onAlbumQueueAdd: _onAlbumQueueAdd,
      onNavigateTag:   _pushTagSearch,
    ));
  }

  void _pushTagSearch(String tag, {String? category}) {
    _pushOnTab('tag:${category ?? ''}:$tag', (_) => SearchScreen(
      initialTags:     [tag],
      initialTagCategory: category,
      onFileReady:     _onSingleLocalFileReady,
      onPlayAlbum:     _startAlbumQueue,
      onQueueAdd:      _onQueueAdd,
      onAlbumQueueAdd: _onAlbumQueueAdd,
    ));
  }

  /// Demozoo production chip (migs 161-163) → its screen, on the ACTIVE tab
  /// navigator; the full player is restored on the way back, exactly like a
  /// tag search.
  /// Group chip (server migs 201/202) → its screen, on the ACTIVE tab
  /// navigator, player restored on the way back — same contract as a tag
  /// search. NOT a tag search: only this screen lists a group's productions.
  void _pushGroup(String name, {String? tagId}) {
    _pushOnTab('group:$name', (_) => GroupScreen(
      name:            name,
      tagId:           tagId,
      onTap:           _downloadAndPlayOnline,
      onPlayAlbum:     _startAlbumQueue,
      onQueueAdd:      _onQueueAdd,
      onAlbumQueueAdd: _onAlbumQueueAdd,
      onFileReady:     _onSingleLocalFileReady,
    ));
  }

  /// projectM preset management, opened from the visualizer's source button.
  /// On the tab navigator like every other screen, so the mini player and the
  /// bottom bar stay put and the full player comes back on the way out.
  ///
  /// Closing the player FIRST is what makes that visible: [_pushOnTab] pushes
  /// on the tab navigator, which lives UNDER the player overlay — pushed with
  /// the player still up, the screen opens behind it and the tap looks like it
  /// only dismissed the sheet. Every other in-player navigation does the same;
  /// they get it for free because their chip lives in a sheet that pops itself.
  /// The restore-on-return promise survives: [_pushOnTab] reads the intent
  /// sequence after this bump, not before.
  void _pushPresets() {
    _closePlayerOverlay();
    _pushOnTab('presets', (_) => const PresetScreen());
  }

  void _pushProduction(int productionId, {String? title}) {
    _pushOnTab('production:$productionId', (_) => ProductionScreen(
      productionId: productionId,
      title:        title,
      onPlayAlbum:  _startAlbumQueue,
    ));
  }

  /// Opens the full player. It is an OVERLAY, not a route (see [_playerCtrl]):
  /// opening is mounting it and running the animation forward.
  void _openFullPlayer() {
    // Nothing current (e.g. the playing file was just deleted): don't reopen
    // the player when a pushed screen (subsong list, album view) pops back.
    if (_controller.filePath == null) return;
    _mountPlayer();
    _playerCtrl.forward();
  }

  /// The player widget itself. Built fresh on each frame the overlay is
  /// mounted; every navigation callback closes it through `onHostClose`.
  PlayerScreen _buildPlayerScreen() {
    return PlayerScreen(
      controller:    _controller,
      onHostClose:   _closePlayerOverlay,
      hostController: _playerCtrl,
      // ⚠️ Résolu À L'APPEL, jamais capturé: ce widget est bâti UNE fois (il
      // est le `child:` de l'AnimatedBuilder du overlay, exprès — le sous-arbre
      // est lourd), donc un conteneur capturé ici survivait au changement de
      // piste. Le rappel, lui, redemande à chaque build du lecteur.
      onNavigateSubsongs: () {
        var c = _currentContainerResult();
        if (c == null) return;
        // Un conteneur LOCAL n'a pas d'autre identité que son chemin: l'écran
        // en tire sa clé de bibliothèque et ses lignes le fichier à jouer.
        if (c.songId.isEmpty && c.localPath == null &&
            _controller.filePath != null) {
          c = c.copyWith(localPath: _controller.filePath);
        }
        _openSubsongList(c);
      },
      // Le NOM du conteneur, pour que la ligne d'album l'affiche au lieu d'un
      // libellé générique quand le fichier n'appartient à aucun album — le cas
      // de hvsc/asma/modland.
      // `containerName` et non `displayTitle`: la ligne d'un conteneur EST
      // celle de sa sous-chanson 0, qui porte son propre titre (STIL nomme la
      // piste 1 de « One Man and his Droid » « Space Game ») — voir
      // SearchResult.containerName.
      subsongContainerName: () => _currentContainerResult()?.containerName,
      onRedownload: _redownloadCurrentTrack,
      // Raccourci vers l'onglet Réglages: le lecteur est un OVERLAY, il se
      // ferme (comme pour album/artiste) puis on bascule d'onglet — pousser
      // une route par-dessus laisserait le lecteur monté derrière.
      // ⚠️ JAMAIS un index LITTÉRAL: l'index d'un onglet est celui de son
      // rang dans l'enum, et insérer un onglet au milieu les décale tous.
      // C'est arrivé — « Local » ajouté en 3e position a fait pointer ce
      // raccourci sur STATS (4 = Réglages avant, Stats après), et le menu
      // « … » du lecteur ouvrait le mauvais écran sans rien signaler.
      onNavigateSettings: () => _onTabSelected(ShellTab.settings.index),
      // Réglages du MOTEUR: poussés DANS l'onglet courant, pas sur le
      // navigateur racine. C'est ce qui les affiche avec le mini-lecteur — un
      // push racine recouvre toute la coquille —, et `_pushOnTab` arme en plus
      // la promesse de retour au lecteur plein écran.
      onNavigateEngineSettings: (slug) {
        final screen = engineSettingsScreen(slug);
        if (screen == null) return;
        _pushOnTab('engine-settings:$slug', (_) => screen);
      },
      onNavigateAlbum: _pushAlbumScreen,
      onNavigateArtist: _pushArtistScreen,
      onNavigateTag: _pushTagSearch,
    );
  }

  static const double _kQueuePanelWidth = 280.0;

  /// Hauteur que le mini-lecteur occupe en bas de fenêtre, marges comprises
  /// (2 px de progression + 2×5 de padding + 40 de ligne + `_kGlassInset` en
  /// haut et en bas). Le panneau de queue s'en réserve autant en bas: le
  /// mini-lecteur est dessiné PAR-DESSUS lui.
  static const double _kMiniPlayerReserve = 72.0;

  @override
  Widget build(BuildContext context) {
    // Mini lecteur (bureau): l'hôte met la coquille HORS SCÈNE sans la
    // démonter — la file vit dans CET état. Le `Builder` donne à la coquille
    // un contexte SOUS le MediaQuery gelé de l'hôte, sinon elle lirait la
    // largeur de la fenêtre rétrécie et basculerait en disposition téléphone.
    return MiniWindowHost(
      mini: MiniWindowPlayer(
        controller: _controller,
        // File et index: pas de position (stateChanges, pas le tick).
        queuePanel: (context) => ListenableBuilder(
          listenable: _controller.stateChanges,
          builder: (context, _) => _queuePanel(context, compact: true),
        ),
      ),
      child: Builder(builder: _buildShell),
    );
  }

  Widget _buildShell(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= _desktopBreakpoint;
    // Clavier virtuel ouvert: le chrome du bas (mini-lecteur + barre de
    // navigation) s'efface le temps de la saisie. Sur un téléphone il occupe
    // ~120 px sous un clavier qui en prend déjà la moitié de l'écran, et ce
    // n'est jamais ce qu'on regarde en tapant — la croix d'annulation du champ
    // (voir CancelField) est la contrepartie: c'est elle qui referme le
    // clavier, donc qui rend le chrome.
    //
    // La mesure est prise ICI, AU-DESSUS du Scaffold: son `body` est déjà
    // redimensionné pour éviter le clavier, ce qui met à zéro le `viewInsets`
    // que voient ses descendants — le lire plus bas répondrait toujours « pas
    // de clavier ».
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final extendRail = width >= _kExtendedNavRailBreakpoint;
    // A single-track play leaves the queue empty; the panel then shows a
    // one-entry stand-in for the loaded track (see _sidebarQueue), so the
    // overlay stays reachable whenever something is playing.
    final hasQueue = _controller.hasFile;
    final showQueueOverlay = isDesktop && _showSidebarQueue && hasQueue;

    // Home screen (index 0) keeps full width so "recently played" is not
    // squeezed by the queue overlay.  All other screens get right-padding.
    final queuePad = EdgeInsetsDirectional.only(
      end: showQueueOverlay ? _kQueuePanelWidth : 0,
    );
    final body = IndexedStack(
      index: _index,
      children: [
        for (int i = 0; i < _screens.length; i++)
          i == ShellTab.home.index
              ? _screens[i]
              : AnimatedPadding(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  padding: queuePad,
                  child: _screens[i],
                ),
      ],
    );

    // Le rail montre TOUS les onglets, dans l'ordre canonique (celui de
    // `ShellTab`, qui est aussi celui des écrans): un rail n'a pas de « Plus »,
    // et la place ne manque pas.
    final railDestinations = <NavigationRailDestination>[
      for (final t in kShellTabsDefault)
        NavigationRailDestination(
          icon: Icon(t.icon),
          selectedIcon: Icon(t.selectedIcon),
          label: Text(t.label(l10n),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      // Téléchargements: pas un onglet (la sélection n'y va jamais, la ligne
      // pousse un écran), mais une VRAIE destination quand même. Posée en
      // `trailing`, il fallait refaire à la main l'alignement, la typographie
      // et la largeur du rail — et ça se voyait: icône décalée, libellé
      // tronqué en « Télécharge… ». Une destination hérite de tout ça.
      NavigationRailDestination(
        icon: const _DownloadRailIcon(),
        // Ellipse plutôt que débordement si la police système est agrandie:
        // c'est le libellé le plus long du rail.
        label: Text(l10n.downloadsTitle,
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    ];

    // L'indicateur M3 (64×32, taille NON thémable) sortait en pastille
    // écrasée: il est rendu transparent et le surlignage est un CARRÉ arrondi
    // 38×38 dessiné par _NavSquareIcon — plein à la sélection, fantôme au
    // survol (le voile natif, coupé, avait la forme du rectangle 64×32).
    final barDestinations = <NavigationDestination>[
      for (final t in _barTabs)
        NavigationDestination(
          icon: _NavSquareIcon(t.icon),
          selectedIcon: _NavSquareIcon(t.selectedIcon, selected: true),
          label: t.label(l10n),
        ),
      // Dernier emplacement: le groupe qui ne tient pas dans la barre d'un
      // téléphone — il ouvre une feuille au lieu de basculer directement.
      NavigationDestination(
        icon: const _NavDownloadBadge(
            child: _NavSquareIcon(Icons.more_horiz)),
        selectedIcon: const _NavDownloadBadge(
            child: _NavSquareIcon(Icons.more_horiz, selected: true)),
        label: l10n.navMore,
      ),
    ];

    // Drop anywhere on the window. Wrapping the WHOLE Scaffold rather than the
    // content area is deliberate: a file dragged onto the nav rail, the mini
    // player or the queue panel is still a file the user wants played, and
    // hunting for the one valid target is the kind of precision nobody should
    // have to give a music player.
    // The player used to be a route, so Android's back button closed it for
    // free. As an overlay it needs saying. Only fires when THIS route is the
    // one being popped — a sheet opened from inside the player is a route above
    // it and still closes first, which is the order we want.
    //
    // Android: the tabs are NESTED Navigators, and the system back only ever
    // asks the ROOT one — which holds a single route, so back from a detail
    // screen, or from a menu opened inside a tab (the library sort menu),
    // QUIT THE APP (seen on Android TV, where back is the only way out of a
    // menu). Back is therefore always intercepted here on Android and routed:
    // player first, then the current tab's own stack, and only then out.
    final routeBack = Platform.isAndroid;
    return PopScope(
      canPop: !routeBack && !_playerOpen,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_playerOpen) {
          _closePlayerOverlay();
          return;
        }
        if (!routeBack) return;
        final nav = _navKeys[_index].currentState;
        if (nav != null && await nav.maybePop()) return;
        await SystemNavigator.pop();
      },
      child: DropTarget(
      onDragEntered: (_) { if (mounted) setState(() => _dragOver = true); },
      onDragExited:  (_) { if (mounted) setState(() => _dragOver = false); },
      onDragDone: (detail) async {
        if (mounted) setState(() => _dragOver = false);
        await _openDroppedItems(detail.files);
      },
      child: Stack(children: [
        // Android TV: sous le lecteur ouvert, menu, contenu et mini lecteur
        // restent MONTÉS — et focalisables: ↑ depuis les contrôles du
        // lecteur tombait sur le mini lecteur ou le menu, cachés dessous.
        // `excluding` change, la forme de l'arbre non.
        ExcludeFocus(
        excluding: TvFocus.enabled && _playerMounted,
        child: Scaffold(
        // Top-level Row: nav rail (desktop) | content stack
        body: Row(
          children: [
            // Left nav rail — separate from Stack so it's never covered by overlay.
            if (isDesktop) ...[
              // Android TV: le menu est son propre scope de focus — ↑/↓ y
              // restent, et ↓ au bout mène au mini lecteur (tv_focus.dart).
              _tvRailScope(
                NavigationRail(
                extended: extendRail,
                // Fenêtre trop BASSE pour les onglets: ils défilent au lieu
                // de déborder (RenderFlex overflow). Ça arrive pendant qu'on
                // quitte le mini lecteur — la coquille est rendue à une
                // fenêtre encore petite — et sous le plancher de la fenêtre
                // quand le bureau ne l'honore pas.
                scrollable: true,
                // 160 suffisait aux six onglets (« Bibliothèque » est le plus
                // long) mais pas à « Téléchargements », qui sortait tronqué.
                minExtendedWidth: 200,
                selectedIndex: _index,
                onDestinationSelected: _onTabSelected,
                destinations: railDestinations,
                // Brand tint on the selected ICON (and label), matching the
                // bottom bar: 60% veil pill, full-opacity neon glyph on top.
                indicatorColor: cs.secondaryContainer.withValues(alpha: 0.6),
                selectedIconTheme:
                    const IconThemeData(color: _kBrandPink),
                // Un style brut REMPLACE le style hérité ici: sans l'aide, le
                // libellé sélectionné perdait le repli CJK (font_fallback.dart).
                selectedLabelTextStyle: withCjkFallback(const TextStyle(
                    color: _kBrandPink, fontWeight: FontWeight.w600)),
              )),
              const VerticalDivider(width: 1, thickness: 1),
            ],

            // Content column + queue overlay in a Stack.
            // Mini player is at the bottom of the Column so it is never behind the nav rail,
            // but the queue overlay (full-height Positioned) does cover it on the right —
            // which is fine because the close button lives inside the overlay.
            Expanded(
              child: Stack(
                children: [
                  // EXPÉRIMENTATION verre: le mini-lecteur FLOTTE au-dessus du
                  // contenu au lieu de le pousser — c'est la seule façon
                  // d'avoir quelque chose à flouter derrière lui. Le contenu
                  // récupère la place en padding (MediaQuery), sinon la
                  // dernière ligne d'une liste finit sous le verre.
                  // Le chrome condensé rend la place du mini-lecteur au
                  // contenu — l'inset suit l'animation (AnimatedBuilder).
                  AnimatedBuilder(
                    // _controller aussi: l'inset dépend de hasFile, qui change
                    // sans setState du shell (voir _phoneChrome).
                    // (son flux d'ÉTAT: la position n'y joue aucun rôle)
                    animation:
                        Listenable.merge([_chromeT, _controller.stateChanges]),
                    builder: (context, child) => MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        padding: MediaQuery.of(context).padding.copyWith(
                              // La réserve ne vaut que ce que le chrome
                              // RECOUVRE encore. Il attend au bas de la fenêtre
                              // pendant que le clavier est là (voir la note du
                              // Transform plus bas), donc la part qui mord sur
                              // le contenu est ce qui dépasse du clavier — et
                              // elle grandit CONTINÛMENT à mesure qu'il se
                              // referme. Une bascule tout-ou-rien sur « clavier
                              // présent » ferait sauter le contenu d'un bloc à
                              // la toute fin de l'animation, le pop qu'on vient
                              // d'enlever au chrome lui-même.
                              bottom: MediaQuery.of(context).padding.bottom +
                                  math.max(
                                      0.0,
                                      (isDesktop
                                              ? _kGlassInset
                                              : _kNavBarHeight +
                                                  _kNavBarLift +
                                                  _kGlassGap) +
                                          (_controller.hasFile
                                              ? (1 - _chromeT.value) *
                                                  (_kMiniPlayerHeight +
                                                      _kGlassGap)
                                              : 0) -
                                          keyboardInset),
                            ),
                      ),
                      child: child!,
                    ),
                    // Un scroll vertical, n'importe où dans le contenu,
                    // condense le chrome (façon Apple Music); le chrome ne se
                    // ré-étend QUE si l'utilisateur revient TOUT EN HAUT, ou
                    // par le tap sur l'icône condensée / un changement
                    // d'onglet. Il ne se ré-étend JAMAIS tout seul.
                    //
                    // ⚠️ Le scroll qui pilote le chrome est celui que le DOIGT
                    // manipule, et rien d'autre. Les titres de cartes de
                    // l'accueil sont des MarqueeText VERTICAUX: leur retour
                    // animé émet un ScrollUpdateNotification vertical à
                    // pixels == 0, indistinguable ici d'un « revenu tout en
                    // haut » — le chrome se défaisait donc tout seul une
                    // seconde ou deux après l'arrêt du scroll. On retient donc
                    // la PROFONDEUR du scrollable dont le drag a démarré
                    // (dragDetails non nul: une animation de marquee n'en a
                    // pas) et on n'écoute que celui-là, jusqu'à la fin de son
                    // activité balistique.
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (n) {
                        if (isDesktop || !_controller.hasFile) return false;
                        if (n.metrics.axis != Axis.vertical) return false;
                        if (n is ScrollStartNotification) {
                          if (n.dragDetails != null) _chromeDragDepth = n.depth;
                          return false;
                        }
                        if (n is ScrollEndNotification) {
                          if (n.depth == _chromeDragDepth) {
                            _chromeDragDepth = null;
                          }
                          return false;
                        }
                        if (n is! ScrollUpdateNotification) return false;
                        if (n.depth != _chromeDragDepth) return false;
                        final atTop = n.metrics.pixels <=
                            n.metrics.minScrollExtent + 1;
                        if (atTop) {
                          _setChromeCondensed(false);
                        } else if ((n.scrollDelta ?? 0).abs() > 0.5) {
                          _setChromeCondensed(true);
                        }
                        return false;
                      },
                      child: body,
                    ),
                  ),
                  // Queue panel — full-height overlay, blurred background.
                  //
                  // ⚠️ CLÉ OBLIGATOIRE, sur celui-ci comme sur le mini-lecteur
                  // juste en dessous. Cet enfant est CONDITIONNEL et le
                  // mini-lecteur le suit désormais dans le Stack: sans clé,
                  // Flutter réapparie les enfants par POSITION, donc chaque
                  // bascule de la queue décale le mini-lecteur d'un cran et
                  // désactive/réactive son élément — or il porte un GlobalKey,
                  // et cette réactivation tombe pendant le layout d'un
                  // LayoutBuilder: « A _RenderLayoutBuilder was mutated in
                  // _RenderLayoutBuilder.performLayout ». Avec des clés,
                  // l'appariement se fait par identité et l'élément est réutilisé.
                  if (showQueueOverlay)
                    Positioned(
                      key: const ValueKey('queue-panel'),
                      top: 0,
                      bottom: 0,
                      right: 0,
                      width: _kQueuePanelWidth,
                      child: ClipRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: cs.surface.withValues(alpha: 0.7),
                              border: Border(
                                left: BorderSide(
                                  color: cs.outlineVariant.withValues(alpha: 0.4),
                                  width: 1,
                                ),
                              ),
                            ),
                            // Le mini-lecteur passe PAR-DESSUS ce panneau (il
                            // est après lui dans le Stack), donc les dernières
                            // lignes de la queue doivent lui laisser sa place —
                            // sinon la piste du bas est définitivement cachée.
                            padding: EdgeInsets.only(
                              bottom: _controller.filePath == null
                                  ? 0
                                  : _kMiniPlayerReserve,
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: ListenableBuilder(
                                    // File et index: pas de position.
                                    listenable: _controller.stateChanges,
                                    builder: (context, _) => _queuePanel(
                                      context,
                                      onClose: () => setState(
                                          () => _showSidebarQueue = false),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  Positioned(
                    // Voir la note sur le panneau de queue: clé obligatoire, le
                    // sous-arbre porte un GlobalKey et son voisin est conditionnel.
                    key: const ValueKey('bottom-chrome'),
                    left: 0,
                    right: 0,
                    // `extendBody` fait descendre le corps jusqu'au bas de la
                    // fenêtre: sans ce décalage, le mini-lecteur se retrouve
                    // SOUS la barre de navigation, invisible. En mode barre
                    // latérale il n'y a pas de barre du bas, mais la dalle ne
                    // doit pas toucher le bas de la fenêtre pour autant.
                    bottom: (isDesktop ? _kGlassInset : _kNavBarLift) +
                        MediaQuery.of(context).padding.bottom,
                    // Le chrome ATTEND SOUS le clavier au lieu de disparaître.
                    //
                    // Le démonter tant que `viewInsets.bottom > 0` le faisait
                    // « pop » à la fin: cet inset ne tombe pas d'un coup, il
                    // décroît sur toute l'animation de fermeture du clavier, et
                    // le seuil n'est franchi qu'au dernier instant — le chrome
                    // apparaissait donc d'un bloc une fois le clavier parti.
                    //
                    // Le `body` du Scaffold est déjà rétréci pour éviter le
                    // clavier: sans rien faire, le chrome se poserait SUR le
                    // clavier (ce qu'on ne veut pas non plus). On le retranslate
                    // donc de la hauteur exacte de l'inset, ce qui le remet au
                    // bas de la FENÊTRE — hors champ derrière le clavier, et il
                    // remonte en verrouillage avec lui, sans transition à nous.
                    // Rien à masquer: le clavier est une surface du SYSTÈME,
                    // dessinée par-dessus la fenêtre.
                    // Une fois le chrome ENTIÈREMENT hors fenêtre, on cesse
                    // de le peindre: sa dalle de verre porte un BackdropFilter,
                    // qu'il serait dommage de payer à chaque frame de frappe.
                    // Le seuil est franchi alors qu'il est déjà invisible, donc
                    // ça ne réintroduit aucun « pop » — et `Offstage` garde
                    // l'état (le sous-arbre porte un GlobalKey, il ne doit
                    // surtout pas être désactivé).
                    child: Offstage(
                    offstage: keyboardInset >
                        _kNavBarHeight +
                            _kNavBarLift +
                            _kGlassGap +
                            _kMiniPlayerHeight +
                            MediaQuery.of(context).padding.bottom,
                    child: Transform.translate(
                    offset: Offset(0, keyboardInset),
                    child: AnimatedPadding(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsetsDirectional.only(
                        // Même marge dans les deux dispositions: en mode
                        // barre latérale la dalle touchait le bord droit de la
                        // fenêtre et le séparateur du rail à gauche.
                        start: _kGlassInset,
                        // La queue ne PREND PLUS de largeur au mini-lecteur:
                        // il passe PAR-DESSUS (il est désormais après elle dans
                        // le Stack). Lui retrancher les 320 px du panneau le
                        // réduisait à 267 px sur une fenêtre étroite avec le
                        // rail — moins que la somme de ses enfants fixes, d'où
                        // « A RenderFlex overflowed by 1.00 pixels ». Une barre
                        // de transport n'a pas de largeur souple: la seule
                        // place qu'on peut lui rendre est celle du panneau.
                        end: _kGlassInset,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const DownloadBanner(),
                          // Import / suppression locale en cours (LocalOps):
                          // visible d'où qu'on soit, pas seulement sur
                          // l'écran Local.
                          const LocalOpsBanner(),
                          // Carried up with the opening player while the two
                          // cross-fade, so the bar does not sit still under a
                          // screen that is visibly growing out of it.
                          // Sur téléphone, mini-lecteur + barre vivent dans
                          // _phoneChrome (chrome condensable façon Apple
                          // Music); en desktop le mini-lecteur reste seul.
                          if (isDesktop)
                            AnimatedBuilder(
                              animation: _playerCtrl,
                              builder: (context, child) =>
                                  Transform.translate(
                                offset: Offset(0, _miniPlayerFollow()),
                                child: child,
                              ),
                              child: _buildMiniPlayer(isDesktop),
                            )
                          else
                            _phoneChrome(context, cs, barDestinations),
                        ],
                      ),
                    ),
                    ),
                    ),
                  ),

                ],
              ),
            ),
          ],
        ),
        // EXPÉRIMENTATION verre: la barre de navigation N'EST PLUS dans le
        // slot `bottomNavigationBar` du Scaffold. Elle y ajoutait la marge de
        // sécurité du bas à sa propre hauteur (SafeArea interne), et la dalle
        // de verre s'étirait donc jusqu'au bord de l'écran sur iPhone alors
        // que les icônes tenaient dans leurs 52 px. `removePadding` n'a pas
        // suffi. Elle est maintenant posée dans le MÊME overlay que le
        // mini-lecteur, dans une boîte dont nous fixons la hauteur — plus
        // aucune couche intermédiaire ne peut la gonfler.
        extendBody: true,
        ),
        ),
        // The FULL PLAYER — last, so it covers the nav bar, the mini player and
        // the drop feedback, exactly as its route used to. It is the real
        // screen at every point of the animation: that is the whole reason it
        // stopped being a route (see _playerCtrl).
        if (_playerMounted)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _playerCtrl,
              // Built ONCE per animation frame instead of rebuilt: the player
              // subtree is heavy (visualizer, artwork) and only its offset
              // changes while it rises.
              //
              // The Scaffold and the ScaffoldMessenger came FREE with the route
              // and had to move with the player: without the Scaffold there is
              // no Material ancestor and every InkResponse inside asserts
              // ("No Material widget found", hundreds per frame); without its
              // own messenger, a SnackBar fired from inside the player lands on
              // the Scaffold BENEATH it — invisible under a full-screen player.
              // Transparent, because the visible surface is the capped, centred
              // slab PlayerScreen paints itself.
              child: ScaffoldMessenger(
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  body: _buildPlayerScreen(),
                ),
              ),
              builder: (context, child) {
                final v = _playerCtrl.value;
                final screen = MediaQuery.sizeOf(context);
                final full = Offset.zero & screen;
                // The player GROWS OUT OF the mini player rather than sliding
                // in from the screen edge: at 0 the window on it is the bar's
                // own rect, at 1 the whole screen. Its content is laid out at
                // full size the entire time (OverflowBox), so nothing reflows
                // while it opens — only the window and the corner radius move.
                final from = _openFromRect ?? full;
                // TWO SPEEDS, and that is the point. Escaping the bar — going
                // full width and dropping to the bottom edge — happens in the
                // first few pixels of travel: it is a change of IDENTITY, not a
                // distance, and stretching it over the whole drag made the
                // player look like a growing box rather than something that
                // came out of the bar. The TOP edge then follows the finger
                // linearly for the rest, which is the part that IS a distance.
                final e = (v / _kEmergeFraction).clamp(0.0, 1.0);
                final p = ((v - _kEmergeFraction) / _kPushFraction)
                    .clamp(0.0, 1.0)
                    .toDouble();
                // Chrome condensé (1 ligne): la pastille de nav est à GAUCHE
                // du mini-lecteur, chassée au rythme de v — le bord gauche du
                // lecteur doit avancer au MÊME rythme (il la pousse), pas en
                // 12 % (il la recouvrait pendant qu'elle partait lentement).
                final leftT = ui.lerpDouble(e, v, _chromeT.value)!;
                final rect = Rect.fromLTRB(
                  // Beat 1: full width (left edge paced by the condensed pill).
                  ui.lerpDouble(from.left,   0,              leftT)!,
                  // Beat 3: the top edge under the finger, all the way.
                  ui.lerpDouble(from.top,    0,              v)!,
                  ui.lerpDouble(from.right,  screen.width,   e)!,
                  // Beat 2: down over the nav bar, in step with it leaving.
                  ui.lerpDouble(from.bottom, screen.height,  p)!,
                );
                final radius = ui.lerpDouble(18, 20, e)!;
                // The cross-fade rides the SAME fast phase: past it the bar is
                // fully covered and the two must already read as one object.
                final fade = (v / _kFadeEnd).clamp(0.0, 1.0);
                return Stack(children: [
                    // The scrim the modal barrier used to draw.
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ColoredBox(
                          color: Colors.black.withValues(alpha: 0.55 * v),
                        ),
                      ),
                    ),
                    Positioned.fromRect(
                      rect: rect,
                      child: Opacity(
                        opacity: fade,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(radius),
                          child: OverflowBox(
                            alignment: Alignment.topCenter,
                            minWidth: screen.width,
                            maxWidth: screen.width,
                            minHeight: screen.height,
                            maxHeight: screen.height,
                            child: child,
                          ),
                        ),
                      ),
                    ),
                ]);
              },
            ),
          ),
        // Feedback while a drag hovers. IgnorePointer or it would eat the drop
        // it is announcing.
        if (_dragOver)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.10),
                  border: Border.all(color: cs.primary, width: 3),
                ),
              ),
            ),
          ),
      ]),
    ),
    );
  }
}

/// Wraps a screen in its own Navigator so pushes from that screen
/// stay within the tab content area.
class _TabNavigator extends StatelessWidget {
  final GlobalKey<NavigatorState> navKey;
  final Widget child;
  final NavigatorObserver? observer;

  const _TabNavigator(
      {required this.navKey, required this.child, this.observer});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navKey,
      observers: observer == null ? const [] : [observer!],
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => child,
      ),
    );
  }
}

/// Mirrors one tab's route names into a plain list. An observer rather than
/// bookkeeping inside the push helper, because plenty of screens push their
/// own routes directly (an album opening an artist): missing those would make
/// the list claim a stale screen is on top, and the next push would be
/// wrongly skipped.
class _TabRouteObserver extends NavigatorObserver {
  final List<String?> stack;
  _TabRouteObserver(this.stack);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    stack.add(route.settings.name);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _drop(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _drop(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null) _drop(oldRoute);
    if (newRoute != null) stack.add(newRoute.settings.name);
  }

  // Remove by NAME from the top down: a pop is normally the last entry, but
  // popUntil removes several and out of order.
  void _drop(Route<dynamic> route) {
    final i = stack.lastIndexOf(route.settings.name);
    if (i >= 0) stack.removeAt(i);
  }
}

/// Rewamp brand accent tinting the selected nav GLYPH. Hot neon magenta —
/// the sunset sun's deep magenta (0xFFE81E8C, platform_artwork.dart) pushed
/// to full brightness: the soft pink 0xFFFF6FB4 read as dull on the chrome.
const Color _kBrandPink = Color(0xFFFF1E8C);

/// Nav-bar icon with OUR square highlight: filled (secondaryContainer) when
/// selected, ghost (low-alpha onSurface) on hover — same 38×38 rounded-square
/// geometry in both states. Exists because the M3 indicator/overlay pair is
/// locked to a 64×32 rectangle: indicator size isn't themable and the
/// hover/pressed veil is drawn at that same shape, so both are disabled on the
/// NavigationBar (indicatorColor/overlayColor transparent) and the highlight
/// lives here instead.
class _NavSquareIcon extends StatefulWidget {
  final IconData icon;
  final bool selected;

  const _NavSquareIcon(this.icon, {this.selected = false});

  @override
  State<_NavSquareIcon> createState() => _NavSquareIconState();
}

class _NavSquareIconState extends State<_NavSquareIcon> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit:  (_) => setState(() => _hover = false),
      // Painted veil-first: the selected square is a 60% veil over the glass
      // (chrome shows through), then the glyph on top at FULL opacity so the
      // brand neon keeps its punch.
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: widget.selected
              ? cs.secondaryContainer.withValues(alpha: 0.6)
              : _hover
                  ? cs.onSurface.withValues(alpha: 0.08)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(widget.icon),
      ),
    );
  }
}

/// Wraps the « … » nav icon with the download-queue counter — one glance says
/// work is queued without opening the menu.
class _NavDownloadBadge extends StatelessWidget {
  final Widget child;

  const _NavDownloadBadge({required this.child});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      // downloadStatus too: a play-path download runs outside the manager but
      // still counts as download activity.
      listenable:
          Listenable.merge([DownloadManager.instance, RewampDb.downloadStatus]),
      builder: (context, _) {
        final n = downloadActivityCount();
        if (n == 0) return child;
        return Badge.count(count: n, child: child);
      },
    );
  }
}

/// Manager jobs + the direct (play-path) download when one is running outside
/// the manager — the number every downloads badge shows.
int downloadActivityCount() {
  final mgr = DownloadManager.instance;
  final direct = mgr.active == null &&
      RewampDb.downloadStatus.value != null &&
      RewampDb.downloadStatus.value!.error == null;
  return mgr.count + (direct ? 1 : 0);
}

/// L'icône de la ligne « Téléchargements » du rail: l'état de la file (en
/// pause / en cours) et sa pastille de compte, sur l'ICÔNE seule — dans un
/// rail déployé, une pastille posée sur toute la ligne atterrirait au bout du
/// libellé. Elle s'abonne elle-même, pour ne pas reconstruire le rail entier à
/// chaque avancée de téléchargement.
class _DownloadRailIcon extends StatelessWidget {
  const _DownloadRailIcon();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable:
          Listenable.merge([DownloadManager.instance, RewampDb.downloadStatus]),
      builder: (context, _) {
        final n = downloadActivityCount();
        final icon = Icon(DownloadManager.instance.paused
            ? Icons.pause_circle_outline
            : Icons.download_outlined);
        return n > 0 ? Badge.count(count: n, child: icon) : icon;
      },
    );
  }
}

/// Les actions des raccourcis clavier (app_shortcuts.dart), reliées à l'état
/// de la coquille. Une classe à part plutôt que `_AppShellState implements
/// AppShortcutActions`: l'état n'a pas à exposer vingt méthodes publiques.
class _ShellShortcutActions implements AppShortcutActions {
  final _AppShellState _s;
  _ShellShortcutActions(this._s);

  PlayerController get _c => _s._controller;
  BuildContext get _ctx => _s.context;
  bool get _mounted => _s.mounted;

  @override
  void playPause() {
    if (!_c.hasFile && _s._queue.isEmpty) return;
    logTransport('toggle', source: 'keyboard');
    _c.togglePlay();
  }

  @override
  void prevTrack() {
    logTransport('prev', source: 'keyboard');
    _c.goPrev();
  }

  @override
  void nextTrack() {
    logTransport('next', source: 'keyboard');
    _c.goNext();
  }

  @override
  void seekBy(double seconds) {
    if (!_c.hasFile) return;
    final max = _c.duration > 0 ? _c.duration : double.infinity;
    _c.seek((_c.position + seconds).clamp(0.0, max).toDouble());
  }

  @override
  void seekToFraction(double fraction) {
    if (!_c.hasFile || _c.duration <= 0) return;
    _c.seek(_c.duration * fraction);
  }

  @override
  void cycleRepeat() => _c.cycleLoopMode();

  @override
  void toggleShuffle() => _c.toggleShuffle();

  @override
  void toggleFavorite() {
    if (!_c.hasFile) return;
    _c.toggleFavorite();
  }

  /// Pas de 0,1 × flottant: on arrondit au dixième, sinon 0,1 + 0,1 + 0,1
  /// n'est jamais 0,3 et le « = » de retour n'y retombe pas non plus.
  @override
  void changeSpeed(double delta) {
    final s = UserSettings.instance;
    final v = ((s.playbackSpeed + delta) * 10).round() / 10.0;
    s.playbackSpeed = v.clamp(0.2, 3.0).toDouble();
  }

  @override
  void resetSpeed() => UserSettings.instance.playbackSpeed = 1.0;

  /// La taille LOGIQUE de la fenêtre, lue sur la vue et pas sur un
  /// `MediaQuery`: en mode mini la coquille vit sous une taille GELÉE.
  Size _windowSize() {
    final view = View.of(_ctx);
    return view.physicalSize / view.devicePixelRatio;
  }

  @override
  void toggleMiniWindow() {
    final mw = MiniWindow.instance;
    if (!mw.available) return;
    mw.toggle(_windowSize());
  }

  @override
  void toggleMiniViz() {
    final mw = MiniWindow.instance;
    if (!mw.available) return;
    if (mw.isMini) {
      mw.setVizMode(!mw.vizMode);
    } else {
      mw.setVizMode(true);
      mw.enter(_windowSize());
    }
  }

  @override
  void toggleAlwaysOnTop() {
    if (!MiniWindow.alwaysOnTopSupported) return;
    MiniWindow.instance
        .setAlwaysOnTop(!UserSettings.instance.windowAlwaysOnTop);
  }

  @override
  void togglePlayer() {
    if (_s._playerOpen) {
      _s._closePlayerOverlay();
    } else {
      _s._openFullPlayer();
    }
  }

  @override
  bool escape() {
    if (_s._playerOpen) {
      final p = ShortcutTargets.player;
      if (p != null && p.queueOpen) {
        p.toggleQueue();
      } else {
        _s._closePlayerOverlay();
      }
      return true;
    }
    if (_s._showSidebarQueue) {
      // ignore: invalid_use_of_protected_member
      _s.setState(() => _s._showSidebarQueue = false);
      return true;
    }
    return false;
  }

  @override
  void toggleQueuePanel() {
    if (!_mounted) return;
    final p = ShortcutTargets.player;
    if (_s._playerOpen && p != null) {
      p.toggleQueue();
      return;
    }
    final mw = MiniWindow.instance;
    if (mw.isMini) {
      mw.setQueueOpen(!mw.queueOpen);
      return;
    }
    // ignore: invalid_use_of_protected_member
    _s.setState(() => _s._showSidebarQueue = !_s._showSidebarQueue);
  }

  @override
  void focusSearch() {
    if (_s._playerOpen) _s._closePlayerOverlay();
    if (_s._index != ShellTab.search.index) {
      _s._onTabSelected(ShellTab.search.index);
    }
    _s._searchFocusTick.value++;
  }

  @override
  void selectTab(int index) {
    if (index < 0 || index >= ShellTab.values.length) return;
    if (_s._playerOpen) _s._closePlayerOverlay();
    _s._onTabSelected(index);
  }

  /// ⌘O: OUVRIR, pas importer — le même entonnoir que le dépôt et le double
  /// clic (`_openLocalPaths`: dépliage, feuille « quand l'entendre »,
  /// filtrage).
  @override
  Future<void> openFiles() async {
    final picked = await pickAnyFilePaths(PickerSlot.music);
    if (picked.isEmpty || !_mounted) return;
    await PickerMemory.rememberFile(PickerSlot.music, picked.first);
    if (!_mounted) return;
    await _s._openLocalPaths(picked);
  }

  @override
  Future<void> linkFolder() async {
    await withPickedFolder<void>(
      (path) => LocalRoots.instance.link(path),
      slot: PickerSlot.music,
    );
  }

  /// Le panneau ⓘ vit dans le lecteur: fermé, on l'ouvre d'abord (le panneau
  /// viendra au second appui, et le troisième le referme).
  @override
  void toggleInfo() {
    if (!_c.hasFile) return;
    final p = ShortcutTargets.player;
    if (p != null && _s._playerOpen) {
      p.toggleInfo();
    } else {
      _s._openFullPlayer();
    }
  }

  @override
  void toggleDownloads() => _s._toggleDownloads();

  @override
  void openSettings() {
    if (_s._playerOpen) _s._closePlayerOverlay();
    _s._onTabSelected(ShellTab.settings.index);
  }

  @override
  void showHelp() => KeyboardShortcutsScreen.show(_ctx);
}

/// Android TV: le menu latéral devient son propre scope de focus (↑/↓ y
/// restent, ↓ au bout mène au mini lecteur — tv_focus.dart). Ailleurs, rien:
/// sur le bureau un scope piégerait la touche Tab dans le menu.
Widget _tvRailScope(Widget rail) => TvFocus.enabled
    ? FocusScope(node: TvFocus.railScope, child: rail)
    : rail;
