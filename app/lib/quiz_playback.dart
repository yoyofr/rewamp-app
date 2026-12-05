// Blind test — jouer un extrait SANS rien révéler ni rien compter.
//
// ⚠️ Le lecteur de l'app (PlayerController.loadFile) publie tout ce qu'il
// charge: récents et Stats (_persistPlay), log_play, « En direct », reprise de
// session, centre multimédia, notifications de changement de piste, mini
// lecteur, carte qui clignote sur le visualiseur. Aucun drapeau ne le fait
// taire. La partie le MET DONC DE CÔTÉ: le lecteur est arrêté et replié
// (`hasFile` faux ⇒ son tick, le mini lecteur et la session média se taisent),
// et l'extrait est chargé directement dans le MOTEUR (`RewampAudio`) — un
// moteur qu'aucun de ces observateurs ne lit. À la sortie, AppShell réaffiche
// la piste courante de la file, à l'arrêt (comme au lancement de l'app).
//
// Ce que `loadFile` fait et qu'on refait ici: le moteur choisi pour le
// fichier (« Lire avec… »), l'attente du verrou de chargement (BUSY), la
// session audio (iOS), et une boucle INFINIE (l'extrait ne doit ni finir ni
// enchaîner avant la réponse — le web met la file en repeat-morceau).
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:rewamp_audio/rewamp_audio.dart';

import 'engine_choices.dart';
import 'player_controller.dart';
import 'quiz_core.dart';
import 'quiz_service.dart';
import 'rewamp_db.dart';
import 'search_screen.dart' show downloadAndPlay;

/// Posés par AppShell: mettre le lecteur de côté / le réafficher.
VoidCallback? quizEnterHook;
VoidCallback? quizExitHook;

/// Ce qu'il faut pour jouer un extrait: le fichier sur disque et sa sous-chanson.
class QuizClip {
  final String path;
  final int subsong;
  final double? durationS;
  QuizClip(this.path, this.subsong, this.durationS);
}

class QuizPlayback {
  final PlayerController controller;
  QuizPlayback(this.controller);
  RewampAudio get audio => controller.audio;
  bool _on = false;

  /// Met le lecteur de côté. Idempotent.
  void enter() {
    if (_on) return;
    _on = true;
    quizActive.value = true;
    quizEnterHook?.call();
  }

  /// Arrête l'extrait et rend la main au lecteur. Idempotent.
  void exit() {
    if (!_on) return;
    _on = false;
    audio.stop();
    audio.deviceSuspend();
    quizActive.value = false;
    quizExitHook?.call();
  }

  /// Télécharge (ou retrouve) le fichier d'une ligne, en silence: aucune
  /// boîte de dialogue, aucun message qui nommerait le fichier. null = échec.
  static Future<QuizClip?> fetch(BuildContext context, SearchResult row) async {
    final done = Completer<QuizClip?>();
    try {
      await downloadAndPlay(context, row, (path, label,
          {artist,
          album,
          albumId,
          formatExt,
          onlineId,
          artworkUrl,
          artworkTargetDir,
          subsongIdx = 0,
          durationS,
          subsongCount}) {
        if (!done.isCompleted) {
          done.complete(QuizClip(path, subsongIdx, durationS));
        }
      }, showUI: false);
    } catch (e) {
      debugPrint('[quiz] fetch failed: $e');
    }
    if (!done.isCompleted) done.complete(null);
    return done.future;
  }

  /// Octets que la ligne fera TÉLÉCHARGER (webapp/quiz.js planOf +
  /// quizcore filesOf/filesBytes): le fichier et ses compagnons, ou l'archive
  /// ENTIÈRE de l'album quand la piste n'a pas d'url à elle. null = une taille
  /// manque au catalogue (la ligne passe, comme sur le web).
  static Future<int?> bytesOf(SearchResult r) async {
    if ((r.mirrorUrl ?? r.downloadUrl ?? '').isNotEmpty) {
      if (r.fileSize <= 0 || r.auxFiles.any((a) => a.fileSize <= 0)) {
        return null;
      }
      return r.fileSize + r.auxFiles.fold<int>(0, (a, f) => a + f.fileSize);
    }
    final d = await _albumOf(r);
    return d == null || d.zipSize <= 0 ? null : d.zipSize;
  }

  static final Map<String, Future<AlbumDetails?>> _albums = {};
  static Future<AlbumDetails?> _albumOf(SearchResult r) {
    final id = r.albumId;
    if (id == null || id.isEmpty) return Future.value(null);
    return _albums.putIfAbsent(id, () async {
      try {
        final d = await RewampDb.fetchAlbumDetails(r.album ?? '',
            albumId: id,
            collectionSlug: r.collection.isNotEmpty ? r.collection : null);
        return d.isEmpty ? null : d.first;
      } catch (_) {
        return null;
      }
    });
  }

  static bool _onR2(String? u) =>
      u != null && u.startsWith('https://files.rewamp.app/');

  /// Un NAVIGATEUR peut-il télécharger cette ligne? Règle du web
  /// (quizcore.filesOf `ok`): chaque fichier — le morceau et ses compagnons —
  /// a une url sur files.rewamp.app (miroir, ou origine déjà hébergée), ou, à
  /// défaut d'url, l'archive de l'album y est. Les collections non mirrorées
  /// (jw_pc, jw_x360, midi…) ne passent pas.
  ///
  /// L'app, elle, SAIT les jouer. Mais un quiz tiré ici (sur mesure, partagé
  /// par lien ou enregistré sur le compte; entraînement) doit être le MÊME
  /// sur le web: une question que le web écarte y serait remplacée par une
  /// autre, et le lien ne désignerait plus le même quiz.
  static Future<bool> webPlayable(SearchResult r) async {
    final m = r.mirrorUrl ?? '', d0 = r.downloadUrl ?? '';
    if (m.isNotEmpty || d0.isNotEmpty) {
      return (_onR2(m) || _onR2(d0)) &&
          r.auxFiles.every((a) => _onR2(a.mirrorUrl) || _onR2(a.downloadUrl));
    }
    final d = await _albumOf(r);
    return d != null && (_onR2(d.mirrorZipUrl) || _onR2(d.zipUrl));
  }

  /// Charge l'extrait EN PAUSE, placé à `from` secondes (seek attendu).
  /// Rend la durée annoncée par le moteur, ou null si le chargement échoue.
  Future<double?> load(QuizClip clip,
      {required double Function(double engineDur) startFor}) async {
    audio.stop();
    controller.clearNextTrack();
    final p =
        clip.subsong > 0 ? '${clip.path}?subsong=${clip.subsong}' : clip.path;
    EngineChoices.instance.applyForLoad(audio, clip.path);
    audio.setForcedLoop(2, 0, baseDurationSeconds: clip.durationS ?? 0);
    var code = await audio.loadFileCodeAsync(p);
    for (var waited = 0;
        code == RewampAudio.kErrorBusy && waited < 5000;
        waited += 50) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      code = await audio.loadFileCodeAsync(p);
    }
    if (code != 0 || !_on) return null;
    final dur = audio.durationSeconds;
    final from = startFor(dur);
    if (from > 0) {
      audio.seek(from);
      // Un moteur émulé AVANCE en décodant jusqu'au point: borné.
      final until = DateTime.now().add(const Duration(seconds: 15));
      while (audio.isSeeking() && DateTime.now().isBefore(until)) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        if (!_on) return null;
      }
    }
    return dur;
  }

  /// Lance l'extrait chargé; vrai quand le son AVANCE (le chrono part là).
  Future<bool> play() async {
    await controller.ensureAudioSession?.call();
    if (!_on) return false;
    final p0 = audio.positionSeconds;
    audio.play();
    final until = DateTime.now().add(const Duration(seconds: 10));
    while (DateTime.now().isBefore(until)) {
      if (!_on) return false;
      if (audio.isPlaying &&
          !audio.isSeeking() &&
          audio.positionSeconds > p0 + 0.05) {
        return true;
      }
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
    return false;
  }

  void pause() => audio.pause();
}

/// Lignes d'un fichier à plusieurs morceaux qui ne sont PAS de la musique
/// (échantillons d'un jeu UnExotica: `8svx.wagner`…) — resolve.js isSampleFile.
final _sampleRe = RegExp(
    r'(^|/)(8svx|smp|smpl|ins|sam|samp)\.[^/]+$|\.(8svx|iff|svx)$',
    caseSensitive: false);
bool quizIsSampleFile(String? p) => _sampleRe.hasMatch(p ?? '');

/// La LIGNE jouable d'une question (webapp/quiz.js rowOf): le morceau, ou une
/// piste de l'album — et dans un fichier à plusieurs morceaux, QUEL morceau.
Future<SearchResult?> quizRowOf(QuizQuestion q) async {
  final x = q.item;
  SearchResult? fromMap(QuizRow m) => RewampDb.popularRowToResult(m);
  Future<SearchResult?> inAlbum(SearchResult e) async {
    final albumId = e.albumId;
    if (albumId == null || albumId.isEmpty) return null;
    final rows = await RewampDb.albumTracks(albumId: albumId)
        .catchError((_) => <SearchResult>[]);
    for (final r in rows) {
      if (r.songId == e.songId) return r;
    }
    return null;
  }

  // Série du serveur, question d'album: la piste est NOMMÉE (`track`).
  // ⚠️ sans `subsong_index`: 0 ne résout pas un fichier CONTENEUR.
  if (x['item_type'] == 'album' &&
      q.track != null &&
      (x['album_id'] ?? x['item_id']) == null) {
    final e = (await RewampDb.getSongEntries([
      (songId: q.track!, subsongIndex: null, fileName: null, entryRank: null)
    ]))
        .first;
    if (e == null) return null;
    return _pickEntry(await inAlbum(e) ?? e, q);
  }
  if (x['item_type'] != 'album') {
    var row = fromMap(x);
    if (row == null) return null;
    final top = (x['top_subsong_index'] as num?)?.toInt() ?? 0;
    if (row.subsongs.isEmpty &&
        ((x['track_count'] as num?)?.toInt() ?? 0) > 1) {
      final full = await inAlbum(row);
      if (full != null && full.subsongs.isNotEmpty) return _pickEntry(full, q);
    }
    if (row.subsongs.isEmpty && top > 0) row = row.withSubsong(top);
    return row;
  }
  final albumId = '${x['album_id'] ?? x['item_id']}';
  final rows = (await RewampDb.albumTracks(albumId: albumId))
      .where((r) => r.songId.isNotEmpty)
      .toList();
  if (rows.isEmpty) return null;
  SearchResult? named;
  for (final r in rows) {
    if (r.songId == q.track) named = r;
  }
  return _pickEntry(
      named ??
          rows[(q.trackPick * rows.length).floor().clamp(0, rows.length - 1)],
      q);
}

/// Dans un fichier à plusieurs morceaux (tracklist serveur): celui que le
/// palmarès désigne s'il est un morceau, sinon un tirage par `trackPick`
/// parmi les morceaux — le même pour tous.
SearchResult _pickEntry(SearchResult row, QuizQuestion q) {
  final kids = RewampDb.subsongRowsFromServer(row);
  if (kids.length <= 1) return row;
  final tunes = [
    for (final k in kids)
      if (!quizIsSampleFile(k.filename)) k
  ];
  final list = tunes.isEmpty ? kids : tunes;
  final top = q.track != null && q.track == '${q.item['top_song_id']}'
      ? (q.item['top_subsong_index'] as num?)?.toInt()
      : null;
  if (top != null &&
      top >= 0 &&
      top < kids.length &&
      !quizIsSampleFile(kids[top].filename)) {
    return kids[top];
  }
  return list[(q.trackPick * list.length).floor() % list.length];
}
