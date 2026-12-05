import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'local_db.dart';
import 'rewamp_db.dart';
import 'user_settings.dart';

/// Backup and restore of the user's LOCAL playlists through their account.
///
/// What travels is the playlist, not the audio: the user moves their own files
/// between devices. An entry the catalogue knows comes back downloadable; an
/// entry that is a file of their own comes back as a `ext_ref` snapshot and
/// shows as missing until that file is there (server migration 176 — before it,
/// such entries were dropped silently and the playlist arrived holed).
///
/// The push is a FULL replacement (`reorder_playlist` with the complete entry
/// list): order and duplicates are part of the playlist, and a diff would have
/// to reason about positions that the server re-densifies after every write.
class PlaylistSync {
  PlaylistSync._();

  /// Entry → what to send. Every entry travels with its snapshot (`ext_ref`),
  /// plus its `song_id` when the catalogue knows it — verified against the
  /// server: an entry carrying both comes back COMPLETE, catalogue columns
  /// included, so nothing is lost by always sending both.
  @visibleForTesting
  static PlaylistItemPayload? payloadOf(PlaylistEntry e) => _payloadOf(e);

  static PlaylistItemPayload? _payloadOf(PlaylistEntry e) {
    // The CATALOGUE id, never the local one: a container subsong is stored here
    // as '<uuid>#<i>', which the server's uuid column rejects outright (22P02)
    // — one such entry failed the push of the whole playlist. What '#<i>'
    // encodes (which entry of the tracklist) is carried by the ext_ref below,
    // which every catalogue entry sends precisely for this.
    final songId = catalogueSongId(e.songId);
    // The name the ACCOUNT carried comes first for a catalogue entry: it is the
    // catalogue's own name for the file, the one the server resolves a member
    // of an archive album by, while the copy on disk may have been stored under
    // another extension. It is also all there is for an entry that was pulled
    // and never downloaded here — deriving the name from a path alone sent
    // such an entry back with NO name, and the full replacement then erased
    // from the account which track of the album it was.
    final carried = e.fileName;
    final fileName = (songId != null && songId.isNotEmpty &&
            carried != null && carried.isNotEmpty)
        ? carried
        : e.effectiveFileName ??
            (e.track?.filePath != null ? p.basename(e.track!.filePath) : null);

    // The ext_ref goes along even for a catalogue entry. Two reasons, both
    // measured: a song_id the server does not know is dropped SILENTLY (an
    // entry vanished from a 101-entry playlist on the first round trip), and
    // the file name it carries is what lets another device re-bind a copy the
    // user brought over themselves.
    if (fileName == null || fileName.isEmpty) {
      if (songId == null || songId.isEmpty) {
        // Nothing identifies this entry — it cannot be restored anywhere. Only
        // possible for a row with no snapshot at all (pre-migration-28
        // residue).
        return null;
      }
      // No name, but the entry says WHICH subsong (a rank in the id, or an
      // index): that is a complete identity for a multi-subsong file, and the
      // server refuses such a song without an ext_ref (23514, which failed the
      // push of the whole playlist).
      if ((e.songId ?? '').contains('#') || e.subsongIdx > 0) {
        return PlaylistItemPayload(
          songId: songId,
          extRef: PlaylistExtRef(
            fileName:   '',
            entryPath:  e.entryPath,
            subsongIdx: catalogueSongRef(e.songId, subsongIdx: e.subsongIdx).$2,
            albumId:    e.albumId ?? e.track?.albumId,
          ),
        );
      }
      // A bare id: right for a single-file song. On a multi-track one it names
      // no track at all and the server refuses it — see [push].
      return PlaylistItemPayload(songId: songId);
    }
    final catalogued = songId != null && songId.isNotEmpty;
    return PlaylistItemPayload(
      songId: catalogued ? songId : null,
      // A CATALOGUE entry only needs what the catalogue cannot say: which file
      // and which subsong. Title, artist, album, duration and the local path
      // all come back with the song row, so sending them again costs bytes on
      // every push for nothing (measured on a 100-entry playlist: 25 kB → 12 kB).
      // An out-of-catalogue entry keeps the full snapshot — there it IS the
      // only description of the tune.
      // The album id rides along in BOTH forms, catalogue included: it is
      // exactly what the song row cannot give back when the id is a
      // container's, and without it the receiving device writes a track row
      // with no album — the inert album link and the coverless recents tile.
      extRef: catalogued
          ? PlaylistExtRef(
              fileName:   fileName,
              entryPath:  e.entryPath,
              // The account's value is the entry's RANK in the server
              // tracklist when the local id carries one (`<uuid>#<rank>`):
              // that is how every reader takes it back, translating it to the
              // index the engine plays. Sending the played index instead made
              // an entry drift on each pull-then-push round trip for a file
              // whose numbering is offset (absolute KSS numbers, a .gbs with
              // silent slots).
              subsongIdx:
                  catalogueSongRef(e.songId, subsongIdx: e.subsongIdx).$2,
              albumId:    e.albumId ?? e.track?.albumId,
            )
          : PlaylistExtRef(
              fileName:   fileName,
              relPath:    e.relPath,
              entryPath:  e.entryPath,
              subsongIdx: e.subsongIdx,
              title:      e.track?.title  ?? e.title,
              artist:     e.track?.artist ?? e.artist,
              album:      e.album,
              albumId:    e.albumId ?? e.track?.albumId,
              formatExt:  e.formatExt,
              durationS:  e.durationS,
            ),
    );
  }

  /// Identity of an entry for matching a remote row against a local one: the
  /// catalogue id when there is one, else the file name — plus the subsong,
  /// which distinguishes two entries of the same file.
  ///
  /// The catalogue id is taken in its SERVER form (a local container row is
  /// `<uuid>#<rank>`, the account only knows `<uuid>`), and the file name is
  /// part of the key whenever one is known: the tracks of an archive album all
  /// share one id and subsong 0, and keyed on those alone they were
  /// interchangeable — a pull handed each entry the local file of another.
  @visibleForTesting
  static String entryKey(String? songId, String? path, int subsongIdx,
      {bool named = true}) {
    final name = (path == null || path.isEmpty)
        ? ''
        : p.basename(path).toLowerCase();
    final id = catalogueSongId(songId);
    if (id != null && id.isNotEmpty) {
      return 'S:$id:$subsongIdx:${named ? name : ''}';
    }
    return 'F:$name:$subsongIdx';
  }

  // ── Identity of an entry, for comparing two copies of a playlist ──────────
  //
  // ⚠️ The same track is written in SEVERAL ways depending on the device that
  // added it, all of them valid (measured on one account, 2026-12-03):
  //   - a member of an archive album: `uuid` + name + subsong 0, or
  //     `uuid#rank` + name + subsong = the rank;
  //   - a member of an RSN: its own uuid, or no uuid at all (one the server
  //     does not know comes back null) — same name, same subsong;
  //   - a subsong of a file: with its file name, or without (id + subsong).
  // Comparing (id, name, subsong) took those for different entries and a
  // merge DOUBLED them. So an entry that has a NAME is that name — plus its
  // subsong, except for a member of an archive album, where the name alone
  // says which track and the number is only a rank. An entry WITHOUT a name
  // borrows the one another spelling of the same (id, subsong) carries; the
  // id counts only when no name is to be found.

  static const _sep = '\u0001';

  /// (catalogue id, file name, subsong), as stored in `base_keys`.
  static String _raw(String? songId, String? path, int subsongIdx) {
    final name = (path == null || path.isEmpty)
        ? ''
        : p.basename(path).toLowerCase();
    return '${catalogueSongId(songId) ?? ''}$_sep$name$_sep$subsongIdx';
  }

  /// A LOCAL entry in the form the account knows it — computed from what the
  /// push sends. An entry that is never sent gets an identity of its own.
  static String _localRaw(PlaylistEntry e) {
    final pl = _payloadOf(e);
    if (pl == null) return 'L:${e.rowId}';
    final ref = pl.extRef;
    final name = (ref != null && ref.fileName.isNotEmpty)
        ? ref.fileName
        : ref?.relPath;
    return _raw(pl.songId, name, ref?.subsongIdx ?? 0);
  }

  static String _remoteRaw(SearchResult t) {
    final ref = t.extRef;
    final name = (ref != null && ref.fileName.isNotEmpty)
        ? ref.fileName
        : ref?.relPath;
    return _raw(t.songId, name, t.subsongIdx);
  }

  /// Names (lowercased) that designate ONE file of an album the catalogue
  /// holds as a single song: for those the subsong number is not part of the
  /// identity. Told by the name itself — it is not the catalogue file's own
  /// name. (The extension says nothing: such an album is filed as `.7z`, but
  /// also as `.psf2` or `.spc`.) An RSN is never unpacked: there the number
  /// IS the track.
  static Set<String> _memberNames(List<SearchResult> tracks) {
    final out = <String>{};
    for (final t in tracks) {
      final name = (t.extRef?.fileName ?? '').toLowerCase();
      if (t.songId.isEmpty || name.isEmpty || name.endsWith('.rsn')) continue;
      if (name != t.filename.toLowerCase()) out.add(name);
    }
    return out;
  }

  /// Raw identities → comparable keys (see the note above). [universe] is
  /// every identity in play (both lists and their ancestor): where a nameless
  /// entry looks for the name of its (id, subsong).
  @visibleForTesting
  static List<String> comparableKeys(
      List<String> raws, Set<String> memberNames,
      {List<String>? universe}) {
    final nameOf = <String, String>{};
    for (final r in universe ?? raws) {
      final parts = r.split(_sep);
      if (parts.length != 3 || parts[0].isEmpty || parts[1].isEmpty) continue;
      nameOf.putIfAbsent('${parts[0]}:${parts[2]}', () => parts[1]);
    }
    return [
      for (final r in raws)
        () {
          final parts = r.split(_sep);
          if (parts.length != 3) return r;
          final id = parts[0], sub = parts[2];
          final name =
              parts[1].isNotEmpty ? parts[1] : (nameOf['$id:$sub'] ?? '');
          if (name.isEmpty) return 'S:$id:$sub';
          return memberNames.contains(name) ? 'N:$name' : 'N:$name:$sub';
        }(),
    ];
  }

  @visibleForTesting
  static String rawIdentity(String? songId, String? path, int subsongIdx) =>
      _raw(songId, path, subsongIdx);

  /// Duplicates are legal in a playlist: the n-th occurrence of a key is its
  /// own element, so [A, B, A] holds two distinct A.
  static List<String> _occurrences(List<String> keys) {
    final seen = <String, int>{};
    return [
      for (final k in keys) '$k\u0000${seen[k] = (seen[k] ?? 0) + 1}',
    ];
  }

  /// Three-way merge of a playlist edited on two devices.
  ///
  /// [base] is the list both sides last agreed on, [local] and [remote] what
  /// each made of it. Returned: the merged list, each element pointing at the
  /// side and index it comes from.
  ///
  /// - An entry one side REMOVED stays removed; an entry one side ADDED is
  ///   kept, placed after the entry that preceded it on its own side.
  /// - Order: the local one, unless only the other device reordered.
  /// - No [base] (nothing recorded yet): what both sides share stands for it,
  ///   so nothing is dropped — a removal made on one side comes back, once.
  @visibleForTesting
  static List<({bool remote, int index})> mergeEntryKeys({
    List<String>? base,
    required List<String> local,
    required List<String> remote,
  }) {
    final l = _occurrences(local), r = _occurrences(remote);
    final lSet = l.toSet(), rSet = r.toSet();
    final bList = base != null
        ? _occurrences(base)
        : [for (final k in l) if (rSet.contains(k)) k];
    final bSet = bList.toSet();

    bool keptLocal(String k)  => !(bSet.contains(k) && !rSet.contains(k));
    bool keptRemote(String k) => !(bSet.contains(k) && !lSet.contains(k));

    // Did THIS device change the order of what it kept from the base?
    final localOrder = [for (final k in l) if (bSet.contains(k)) k];
    final baseOrder  = [for (final k in bList) if (lSet.contains(k)) k];
    final localReordered = !listEquals(localOrder, baseOrder);
    final remoteLeads = base != null && !localReordered;

    final lead  = remoteLeads ? r : l;
    final other = remoteLeads ? l : r;
    bool keptLead(String k)  => remoteLeads ? keptRemote(k) : keptLocal(k);
    bool keptOther(String k) => remoteLeads ? keptLocal(k) : keptRemote(k);
    final leadSet = lead.toSet();

    final keys = <String>[];
    final out = <({bool remote, int index})>[];
    for (var i = 0; i < lead.length; i++) {
      if (!keptLead(lead[i])) continue;
      keys.add(lead[i]);
      // An entry both sides hold is always taken from THIS device: it carries
      // the binding to the local file, which the account copy does not.
      final here = remoteLeads ? l.indexOf(lead[i]) : i;
      out.add(here >= 0
          ? (remote: false, index: here)
          : (remote: true, index: i));
    }
    for (var i = 0; i < other.length; i++) {
      final k = other[i];
      if (leadSet.contains(k) || !keptOther(k)) continue;
      // After the nearest entry that preceded it on its own side and made it
      // into the result; at the top when there is none.
      var at = 0;
      for (var j = i - 1; j >= 0; j--) {
        final found = keys.indexOf(other[j]);
        if (found >= 0) {
          at = found + 1;
          break;
        }
      }
      keys.insert(at, k);
      out.insert(at, (remote: !remoteLeads, index: i));
    }
    return out;
  }

  static final _uuidIn = RegExp(
      r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}');

  /// The song the server refused a bare entry for ("playlist entry on
  /// multi-track song `uuid` needs an ext_ref", 23514), or null for any other
  /// error.
  @visibleForTesting
  static String? refusedBareSong(Object error) {
    if (error is! RewampRpcException ||
        error.code != '23514' ||
        !error.message.contains('needs an ext_ref')) {
      return null;
    }
    return _uuidIn.firstMatch(error.message)?.group(0)?.toLowerCase();
  }

  /// Pushes ONE local playlist to the account, creating the remote copy the
  /// first time. Returns the server id, or null when there is no account yet.
  ///
  /// [base] replaces the stored server version as the write's precondition
  /// (conflict resolution): nothing is recorded as "in sync" before the write
  /// has actually succeeded.
  static Future<String?> push(UserPlaylist playlist,
      {bool force = false, DateTime? base}) async {
    var current = playlist;
    // One refusal names ONE song; a playlist can hold several such entries.
    for (var round = 0; ; round++) {
      try {
        return await _pushOnce(current, force: force, base: base);
      } catch (e) {
        final song = refusedBareSong(e);
        if (song == null || round >= 20) rethrow;
        // A bare entry on a multi-track song: no name, no subsong, so nothing
        // says which track it was — it plays an arbitrary one, and the account
        // will never take it. It is removed here rather than left to fail
        // every push of this playlist from now on.
        final dead = [
          for (final e in await LocalDb.instance.getPlaylistEntryRefs(current.id))
            if (catalogueSongId(e.songId)?.toLowerCase() == song &&
                _payloadOf(e)?.extRef == null)
              e.rowId,
        ];
        if (dead.isEmpty) rethrow;
        debugPrint('[PlaylistSync] "${current.name}": ${dead.length} entr(ies) '
            'on $song name no track — removed');
        await LocalDb.instance.removePlaylistEntries(current.id, dead);
        final all = await LocalDb.instance.getPlaylists();
        current = all.where((p) => p.id == current.id).firstOrNull ?? current;
      }
    }
  }

  static Future<String?> _pushOnce(UserPlaylist playlist,
      {required bool force, DateTime? base}) async {
    if (!UserSettings.instance.hasAuthToken) return null;

    // Nothing changed locally since the last successful push → the account copy
    // is already this version. Skipping matters: the push is a FULL replacement,
    // so an unconditional one re-uploaded every entry of every playlist on every
    // sync (100 entries per run here), and it also cleared the "in sync with
    // version X" marker, which then forced the pull to re-download them.
    final localUpdated = playlist.updatedAt.millisecondsSinceEpoch ~/ 1000;
    if (!force &&
        playlist.isSynced &&
        playlist.pushedAt != 0 &&
        localUpdated <= playlist.pushedAt) {
      return playlist.serverId;
    }

    final entries = await LocalDb.instance.getPlaylistEntryRefs(playlist.id);
    final payload = <PlaylistItemPayload>[
      for (final e in entries)
        if (_payloadOf(e) case final pl?) pl,
    ];
    // What the account holds once this push has landed: the ancestor of the
    // next conflict.
    final sentKeys = [
      for (final e in entries)
        if (_payloadOf(e) != null) _localRaw(e),
    ];

    var serverId = playlist.serverId;
    DateTime? serverVersion;

    if (serverId == null || serverId.isEmpty) {
      // ACK PERDU sur une création précédente: le serveur a la playlist, la
      // réponse n'est jamais arrivée, et `serverId` est resté nul — recréer
      // fabrique un DOUBLON de compte (que la pull redescend ensuite en
      // doublon local). L'adoption de la pull ne couvre pas ce cas: elle
      // exige `pushed_at > 0`, or une PREMIÈRE création perdue n'a jamais
      // marqué quoi que ce soit. Avant de créer, on cherche donc au compte
      // une copie du même nom et du même nombre d'entrées QUE RIEN DE LOCAL
      // ne pointe — état transitoire par nature: une copie de compte sans
      // jumelle locale est normalement matérialisée par la pull suivante,
      // donc la trouver ici est la signature de l'ACK perdu.
      try {
        final mine = await RewampDb.listPlaylists(onlyMine: true, limit: 500);
        for (final r in mine) {
          if (!r.isOwned ||
              r.name != playlist.name ||
              r.trackCount != payload.length) {
            continue;
          }
          if (await LocalDb.instance.playlistByServerId(r.id) != null) {
            continue; // une locale la pointe déjà: vraie homonyme, on crée
          }
          debugPrint('[PlaylistSync] create: adopting lost-ack twin '
              '"${r.name}" → ${r.id}');
          await LocalDb.instance.setPlaylistServerLink(playlist.id, r.id,
              serverUpdatedAt: r.updatedAt);
          await LocalDb.instance.setPlaylistPushedState(playlist.id,
              localUpdatedAt: localUpdated,
              entryCount: payload.length,
              baseKeys: sentKeys);
          return r.id;
        }
      } catch (_) {/* la recherche est un bonus: on crée comme avant */}
      final created = await RewampDb.createPlaylist(
        name: playlist.name,
        description: playlist.description,
        entries: payload,
      );
      serverId = created.id;
      serverVersion = created.updatedAt;
    } else if (!force &&
        playlist.dirtyKind == 'append' &&
        playlist.pushedCount > 0 &&
        payload.length > playlist.pushedCount) {
      // Only additions at the END since the last push: send the TAIL. A push is
      // otherwise a FULL replacement, so adding one track to a 100-entry
      // playlist re-uploaded all of it (~12 kB) instead of a few hundred bytes.
      // The server appends in the order given.
      final tail = payload.sublist(playlist.pushedCount);
      final added = await RewampDb.addPlaylistItems(
        playlistId: serverId,
        entries: tail,
        ifUnmodifiedSince: playlist.serverVersion,
      );
      if (added.conflict) {
        // ACK PERDU sur CET append: le serveur l'a appliqué, la réponse s'est
        // perdue, et notre précondition (l'ancienne version) échoue contre la
        // version que NOTRE écriture a produite. La réponse de conflit porte
        // la playlist courante: si son compte d'entrées est exactement le
        // nôtre, l'append a déjà atterri — rejouer la queue la DUPLIQUERAIT
        // (contrairement au conflit ordinaire, où rien n'a été écrit et où
        // rejouer est justement la bonne réponse). On scelle l'état et c'est
        // fini. Compte différent = vraie édition d'un autre appareil, le
        // chemin de conflit ordinaire s'applique.
        // ⚠️ The COUNT alone does not say so: another device that appended as
        // many entries as we did leaves the very same count. Taking that for
        // a lost ack sealed this playlist as in sync while the account held
        // the OTHER device's entry and not ours — and nothing ever came back
        // to it. The content is read and compared.
        final srv = added.playlist;
        var landed = false;
        if (srv != null && srv.trackCount == payload.length) {
          final theirs = await RewampDb.playlistTracks(serverId);
          final members = _memberNames(theirs);
          final theirRaw = [for (final t in theirs) _remoteRaw(t)];
          final all = [...sentKeys, ...theirRaw];
          landed = listEquals(
              comparableKeys(sentKeys, members, universe: all),
              comparableKeys(theirRaw, members, universe: all));
        }
        if (srv != null && landed) {
          debugPrint('[PlaylistSync] append conflict = lost ack '
              '("${playlist.name}", ${payload.length} entries) — sealing');
          await LocalDb.instance.setPlaylistServerLink(playlist.id, serverId,
              serverUpdatedAt: srv.updatedAt ?? added.updatedAt);
          await LocalDb.instance.setPlaylistPushedState(playlist.id,
              localUpdatedAt: localUpdated,
              entryCount: payload.length,
              baseKeys: sentKeys);
          return serverId;
        }
        return _resolveConflict(playlist, serverId, added, force);
      }
      serverVersion = added.updatedAt;
      debugPrint('[PlaylistSync] appended ${tail.length} entr(ies) to '
          '"${playlist.name}"');
    } else {
      // The version this push is based on, VERBATIM: synced_at is truncated to
      // the second, and a truncated precondition makes the server consider its
      // own row newer — every write then came back as a conflict.
      final precondition = base ?? playlist.serverVersion;

      final updated = await RewampDb.updatePlaylist(
        playlistId: serverId,
        name: playlist.name,
        description: playlist.description,
        ifUnmodifiedSince: precondition,
      );
      if (updated.conflict) {
        return _resolveConflict(playlist, serverId, updated, force);
      }

      final reordered = await RewampDb.reorderPlaylist(
        playlistId: serverId,
        entries: payload,
        // The update above moved the version — base the second write on what it
        // just returned, else our OWN write looks like someone else's.
        ifUnmodifiedSince: updated.updatedAt ?? precondition,
      );
      if (reordered.conflict) {
        return _resolveConflict(playlist, serverId, reordered, force);
      }
      serverVersion = reordered.updatedAt;
    }

    // The write returns the version it produced (mig 182), so the pair is known
    // to be in sync without re-reading the playlist.
    await LocalDb.instance.setPlaylistServerLink(playlist.id, serverId,
        serverUpdatedAt: serverVersion);
    await LocalDb.instance.setPlaylistPushedState(playlist.id,
        localUpdatedAt: localUpdated,
              entryCount: payload.length,
              baseKeys: sentKeys);
    debugPrint('[PlaylistSync] pushed "${playlist.name}" '
        '(${payload.length} entries) → $serverId');
    return serverId;
  }

  /// Another device wrote this playlist between our last sync and this push.
  ///
  /// Nothing was written. The two lists are MERGED against the one both
  /// devices last agreed on ([mergeEntryKeys]): what either side added stays,
  /// what either side removed goes. The local playlist takes the merged list,
  /// then it is pushed on the account's current version — ONCE (two devices
  /// editing in a loop must not ping-pong). Name and description: the local
  /// ones win.
  ///
  /// The current version is only passed along as the precondition, never
  /// stored: recording it before the write succeeds made the next pull take
  /// the playlist for already in sync, and a push that then failed left it out
  /// of reach of both directions.
  static Future<String?> _resolveConflict(UserPlaylist playlist,
      String serverId, PlaylistWriteResult result, bool alreadyRetried) async {
    debugPrint('[PlaylistSync] conflict on "${playlist.name}"'
        '${alreadyRetried ? " — giving up for this run" : " — merging with the account copy"}');
    if (alreadyRetried) return serverId;
    final fresh = result.playlist?.updatedAt ?? result.updatedAt;
    if (fresh == null) return serverId;

    await _mergeWithAccount(playlist, serverId, base: playlist.baseKeys);
    return push(playlist, force: true, base: fresh);
  }

  /// Merges the account's list into the local playlist ([mergeEntryKeys]).
  /// Returns the account's keys, and whether the local list ALREADY equals
  /// them (nothing to push then).
  static Future<({List<String> remoteKeys, bool equal})> _mergeWithAccount(
      UserPlaylist playlist, String serverId,
      {required List<String>? base}) async {
    final tracks = await RewampDb.playlistTracks(serverId);
    final local = await LocalDb.instance.getPlaylistEntryRefs(playlist.id);
    final members = _memberNames(tracks);
    final remoteRaw  = [for (final t in tracks) _remoteRaw(t)];
    final localRaw   = [for (final e in local) _localRaw(e)];
    final all = [...localRaw, ...remoteRaw, ...?base];
    final localKeys  = comparableKeys(localRaw, members, universe: all);
    final remoteKeys = comparableKeys(remoteRaw, members, universe: all);
    if (listEquals(localKeys, remoteKeys)) {
      return (remoteKeys: remoteRaw, equal: true);
    }
    final plan = mergeEntryKeys(
        base: base == null
            ? null
            : comparableKeys(base, members, universe: all),
        local: localKeys,
        remote: remoteKeys);
    var unchanged = plan.length == local.length;
    for (var i = 0; unchanged && i < plan.length; i++) {
      unchanged = !plan[i].remote && plan[i].index == i;
    }
    if (!unchanged) {
      final theirs = await _entriesFromRemote(tracks, [...local]);
      final merged = [
        for (final s in plan) s.remote ? theirs[s.index] : local[s.index],
      ];
      debugPrint('[PlaylistSync] "${playlist.name}": ${local.length} here, '
          '${tracks.length} on the account → ${merged.length} merged');
      // touch: false — the caller pushes right away, on its own precondition.
      await LocalDb.instance.clearPlaylistEntries(playlist.id);
      await LocalDb.instance
          .appendPlaylistEntries(playlist.id, merged, touch: false);
    }
    return (remoteKeys: remoteRaw, equal: false);
  }

  /// ONE-SHOT repair: forgets that the linked playlists are "in sync", so the
  /// pull that follows reads each of them again from the account.
  ///
  /// A playlist could be recorded as in sync while holding other entries than
  /// the account (the count-based lost-ack test above, before it read the
  /// content). Nothing detects that afterwards — both sides believe they
  /// agree. The ACCOUNT copy is taken as it is: merging the two lists there,
  /// with no common ancestor to tell an addition from a leftover, doubled
  /// entries (tried, 2026-12-03). A playlist with an unpushed edit is skipped
  /// by the pull and settled by its push.
  static Future<void> rereadFromAccountOnce() async {
    if (!UserSettings.instance.hasAuthToken ||
        UserSettings.instance.playlistsReread) {
      return;
    }
    await LocalDb.instance.forgetPlaylistSyncMarks();
    UserSettings.instance.playlistCursor = null;
    UserSettings.instance.playlistsReread = true;
  }

  /// Pushes every local playlist. Returns (pushed, failed).
  static Future<(int, int)> pushAll() async {
    final playlists = await LocalDb.instance.getPlaylists();
    var ok = 0, ko = 0;
    for (final pl in playlists) {
      try {
        final id = await push(pl);
        if (id != null) {
          ok++;
        } else {
          ko++;
        }
      } catch (e) {
        debugPrint('[PlaylistSync] push "${pl.name}" FAILED: $e');
        ko++;
      }
    }
    return (ok, ko);
  }

  /// Brings the account's playlists down. A remote playlist already linked to a
  /// local one is REPLACED in place (the account is the reference for a pull);
  /// an unknown one creates a local playlist. Returns (created, updated).
  ///
  /// Server-curated playlists are ignored: only what the user owns
  /// (`is_owned`) is theirs to restore.
  /// [since] asks the server for the playlists whose CONTENT changed since a
  /// cursor (migration 182) instead of listing everything — every write moves
  /// `playlists.updated_at`, so this is exactly "what needs re-reading".
  /// [only] restricts the pass to one playlist (conflict resolution).
  /// [reconcile] additionally DELETES the local playlists the account no longer
  /// has: that requires the FULL list, so it is incompatible with [since].
  static Future<(int, int)> pull(
      {DateTime? since, String? only, bool reconcile = false}) async {
    if (!UserSettings.instance.hasAuthToken) return (0, 0);

    final remote = await RewampDb.listPlaylists(
        onlyMine: true, limit: 500, since: reconcile ? null : since);
    var created = 0, updated = 0;

    if (reconcile) {
      // A deleted playlist leaves no tombstone: it simply stops being listed
      // (spec §6bis). What is linked here and absent there was deleted
      // elsewhere.
      final live = {for (final r in remote) if (r.isOwned) r.id};
      for (final local in await LocalDb.instance.getPlaylists()) {
        final sid = local.serverId;
        if (sid == null || sid.isEmpty) continue; // never pushed: local-only
        if (live.contains(sid)) continue;
        debugPrint('[PlaylistSync] "${local.name}" deleted on another device');
        await LocalDb.instance.deletePlaylist(local.id);
      }
    }

    // Playlists that HAD an account copy and lost the link (pushed_at survives
    // the unlink, server_id does not) — the candidates for adoption below. A
    // playlist that was never backed up is deliberately excluded: backing up is
    // an explicit gesture, and a local-only playlist that happens to share a
    // name and a length with an account one must not be swallowed by it.
    final orphans = [
      for (final p in await LocalDb.instance.getPlaylists())
        if (!p.isSynced && p.pushedAt > 0) p,
    ];

    for (final r in remote) {
      if (!r.isOwned) continue;
      if (only != null && r.id != only) continue;
      var existing = await LocalDb.instance.playlistByServerId(r.id);

      // Nothing local points at this account copy — but it may BE one of ours,
      // arriving back under a new id. Signing into an account merges this
      // device's playlists into it server-side, while the client unlinks its
      // own (their ids belonged to the previous account) and re-pushes them —
      // and pushAll runs BEFORE pull, so the same playlist ends up twice in the
      // account and twice on the device, once more per sign-in. Adopting an
      // orphan of the same name and length instead of creating a second row is
      // what breaks that cycle; the push that follows then UPDATES the account
      // copy rather than creating another.
      var adopted = false;
      if (existing == null) {
        final idx = orphans.indexWhere(
            (o) => o.name == r.name && o.trackCount == r.trackCount);
        if (idx >= 0) {
          existing = orphans.removeAt(idx);
          adopted = true;
          debugPrint('[PlaylistSync] adopting "${r.name}" → ${r.id}');
        }
      }

      // Unchanged since this device last agreed with the account? Then its
      // tracks are already here — skip the round trip. Without this, every
      // sync re-downloaded every entry of every playlist (100 entries here,
      // for nothing). Both sides are the SERVER's updated_at, compared at
      // second granularity (synced_at is stored as unix seconds).
      // An adoption never takes this exit: the synced_at it carries was agreed
      // with the PREVIOUS account and says nothing about this copy.
      final syncedAt = existing?.syncedAt;
      if (!adopted && existing != null && syncedAt != null &&
          r.updatedAt != null &&
          r.updatedAt!.millisecondsSinceEpoch ~/ 1000 <=
              syncedAt.millisecondsSinceEpoch ~/ 1000) {
        continue;
      }

      // Edited here and not pushed yet: replacing the entries now would throw
      // that edit away. The push finds the conflict and MERGES the two lists
      // ([_resolveConflict]); this pass leaves the playlist alone.
      if (!adopted && existing != null && existing.hasUnpushedEdit) {
        debugPrint('[PlaylistSync] "${existing.name}" has an unpushed edit — '
            'left to the push');
        continue;
      }

      final tracks = await RewampDb.playlistTracks(r.id);

      final entries = await _entriesFromRemote(tracks, [
        if (existing != null)
          ...await LocalDb.instance.getPlaylistEntryRefs(existing.id),
      ]);
      // The list both sides now agree on.
      final agreed = [for (final t in tracks) _remoteRaw(t)];

      if (existing != null) {
        await LocalDb.instance.clearPlaylistEntries(existing.id);
        await LocalDb.instance
            .appendPlaylistEntries(existing.id, entries, touch: false);
        if (existing.name != r.name) {
          await LocalDb.instance.renamePlaylist(existing.id, r.name);
        }
        await LocalDb.instance.setPlaylistServerLink(existing.id, r.id,
            serverUpdatedAt: r.updatedAt);
        // The local copy now equals the account's, and no local change was
        // made: mark it pushed too, otherwise the next run re-uploads it.
        await LocalDb.instance.setPlaylistPushedState(existing.id,
            localUpdatedAt: existing.updatedAt.millisecondsSinceEpoch ~/ 1000,
            entryCount: entries.length,
            baseKeys: agreed);
        updated++;
      } else {
        final localId = await LocalDb.instance.createPlaylist(r.name);
        await LocalDb.instance
            .appendPlaylistEntries(localId, entries, touch: false);
        await LocalDb.instance.setPlaylistServerLink(localId, r.id,
            serverUpdatedAt: r.updatedAt);
        final fresh = await LocalDb.instance.playlistByServerId(r.id);
        if (fresh != null) {
          await LocalDb.instance.setPlaylistPushedState(fresh.id,
              localUpdatedAt: fresh.updatedAt.millisecondsSinceEpoch ~/ 1000,
              entryCount: entries.length,
              baseKeys: agreed);
        }
        created++;
      }
    }
    // Advance the content cursor to the newest version seen, so the next run
    // only asks for what moved after it.
    DateTime? maxSeen;
    for (final r in remote) {
      final u = r.updatedAt;
      if (u == null) continue;
      if (maxSeen == null || u.isAfter(maxSeen)) maxSeen = u;
    }
    if (maxSeen != null && only == null) {
      final prev = UserSettings.instance.playlistCursor;
      if (prev == null || maxSeen.isAfter(prev)) {
        UserSettings.instance.playlistCursor = maxSeen;
      }
    }
    debugPrint('[PlaylistSync] pulled: $created created, $updated updated');
    return (created, updated);
  }

  /// Local entries for the rows of an account playlist, in order.
  ///
  /// [known] is what this device already holds for that playlist. The account
  /// copy is authoritative on CONTENT and ORDER, never on where the file
  /// lives: it carries no absolute path, so rebuilding entries from it alone
  /// threw the local binding away and turned entries that played fine into
  /// "missing". [known] is consumed.
  static Future<List<PlaylistEntry>> _entriesFromRemote(
      List<SearchResult> tracks, List<PlaylistEntry> known) async {
    // Duplicates are legal, so a match is CONSUMED rather than reused:
    // [A, B, A] must keep both A bindings, not the first one twice.
    PlaylistEntry? take(String? songId, String? name, int subsongIdx) {
      final want = entryKey(songId, name, subsongIdx,
          named: name != null && name.isNotEmpty);
      final i = known.indexWhere((e) =>
          entryKey(e.songId, e.effectiveFileName, e.subsongIdx,
              // An account entry with no name at all (written before names
              // travelled) can only be matched on its id.
              named: name != null && name.isNotEmpty) == want);
      return i < 0 ? null : known.removeAt(i);
    }

    // The tracks of an ARCHIVE ALBUM come back as the album's row, once per
    // entry: same id, same title. What each one is called is asked of the
    // server by the name it carries, in batches — only for the entries this
    // device has never seen.
    final memberTitles = await _memberCards([
      for (final t in tracks)
        if (_isArchiveMember(t) &&
            !known.any((e) =>
                entryKey(e.songId, e.effectiveFileName, e.subsongIdx) ==
                entryKey(t.songId, t.extRef!.fileName, t.subsongIdx)))
          (songId: t.songId, fileName: t.extRef!.fileName),
    ]);

    final entries = <PlaylistEntry>[];
    for (final t in tracks) {
      final ref = t.extRef;
      final songId = t.songId.isEmpty ? null : t.songId;
      final relPath = ref?.relPath;
      final refName = (ref != null && ref.fileName.isNotEmpty)
          ? ref.fileName
          : null;
      final reuse = take(songId, refName ?? relPath, t.subsongIdx);
      final card = refName == null
          ? null
          : memberTitles['${t.songId}\n${refName.toLowerCase()}'];

      final track = reuse?.track ??
          await LocalDb.instance.findTrackForSnapshot(
            songId:     songId,
            filePath:   reuse?.filePath,
            relPath:    relPath ?? reuse?.relPath,
            fileName:   refName ?? reuse?.fileName,
            entryPath:  ref?.entryPath ?? '',
            subsongIdx: t.subsongIdx,
          );
      entries.add(PlaylistEntry(
        rowId:      0, // assigned by the insert
        track:      track,
        songId:     songId,
        filePath:   track?.filePath ?? reuse?.filePath,
        relPath:    relPath ?? reuse?.relPath,
        fileName:   refName ?? reuse?.fileName,
        entryPath:  ref?.entryPath ?? '',
        subsongIdx: t.subsongIdx,
        // What this device already called the entry, then the member's own
        // card: the row itself is the ALBUM's for a track of an archive.
        title:      ref?.title ?? reuse?.title ?? card?.title ?? t.title,
        artist:     ref?.artist ?? (t.artistNames.isEmpty ? null : t.artistNames.first),
        album:      ref?.album  ?? t.album,
        // Snapshot first, then the catalogue row, then whatever the local
        // entry already knew — a device that pushed before migration 38
        // sends no album_id, and its rows must not lose theirs on a pull.
        albumId:    ref?.albumId ?? t.albumId ?? reuse?.albumId,
        formatExt:  ref?.formatExt ?? t.formatExt,
        durationS:  reuse?.durationS ??
            (card?.durationMs != null
                ? card!.durationMs! / 1000.0
                : _isArchiveMember(t)
                    ? null   // the row's duration is the album's first track
                    : t.durationMs == null ? null : t.durationMs! / 1000.0),
      ));
    }
    return entries;
  }

  static const _kArchiveExts = {'.zip', '.7z', '.rar', '.lha', '.lzh', '.lzx'};

  /// A row of the account's playlist that designates ONE file inside an archive
  /// album: the catalogue row is the archive, the entry names something else.
  static bool _isArchiveMember(SearchResult t) {
    final name = t.extRef?.fileName ?? '';
    if (t.songId.isEmpty || name.isEmpty) return false;
    return _kArchiveExts.contains(p.extension(t.filename).toLowerCase()) &&
        name.toLowerCase() != t.filename.toLowerCase();
  }

  /// The catalogue cards of archive members, keyed `<song id>\n<file name>`.
  /// Best effort: a member the server does not resolve is simply absent.
  static Future<Map<String, SearchResult>> _memberCards(
      List<({String songId, String fileName})> refs) async {
    final out = <String, SearchResult>{};
    if (refs.isEmpty) return out;
    final seen = <String>{};
    final unique = [
      for (final r in refs)
        if (seen.add('${r.songId}\n${r.fileName.toLowerCase()}')) r,
    ];
    final found = await RewampDb.getSongEntries([
      for (final r in unique)
        (songId: r.songId, subsongIndex: null, fileName: r.fileName,
            entryRank: null),
    ]);
    for (var i = 0; i < unique.length; i++) {
      final card = found[i];
      if (card == null) continue;
      out['${unique[i].songId}\n${unique[i].fileName.toLowerCase()}'] = card;
    }
    return out;
  }

  /// Re-pushes a playlist that is ALREADY linked, after a local edit. Silent
  /// no-op when it was never pushed (backing up is an explicit gesture) or when
  /// there is no account. Never throws: a failed sync must not break the edit
  /// the user just made locally.
  static Future<void> pushIfLinked(String localPlaylistId) async {
    try {
      final all = await LocalDb.instance.getPlaylists();
      final pl = all.where((p) => p.id == localPlaylistId).firstOrNull;
      if (pl == null || !pl.isSynced) return;
      await push(pl);
    } catch (e) {
      debugPrint('[PlaylistSync] pushIfLinked($localPlaylistId) failed: $e');
    }
  }

  // ── Organisation: folders + saved server playlists (server migration 178) ──
  //
  // A folder is an organisation decision, not a property of a playlist: the
  // server has no folder concept and cannot derive one. It is therefore carried
  // in the opaque client-state space, under a single key that covers BOTH the
  // local playlists (addressed by their account id) and the saved server ones.

  static const kFoldersKey = 'playlist_folders';
  static const _kFoldersKey = kFoldersKey;

  /// Value equality, key order aside. Postgres `jsonb` REORDERS object keys, so
  /// comparing raw encodings never matched and the key was rewritten on every
  /// sync — exactly the traffic this check exists to avoid.
  static bool sameJson(dynamic a, dynamic b) =>
      jsonEncode(_canon(a)) == jsonEncode(_canon(b));

  static dynamic _canon(dynamic v) {
    if (v is Map) {
      final keys = v.keys.map((k) => k.toString()).toList()..sort();
      return {for (final k in keys) k: _canon(v[k])};
    }
    if (v is List) return [for (final e in v) _canon(e)];
    // 0 and 0.0 must compare equal: a jsonb round trip can change the form.
    if (v is num) return v == v.roundToDouble() ? v.toInt() : v;
    return v;
  }

  /// Snapshot of this device's organisation, in the shape stored server-side.
  ///
  /// Each assignment carries WHEN it was decided (`at`, epoch seconds). Without
  /// it the merge cannot tell an actual decision from a default: a device that
  /// had just received a playlist reported "folder: null" as loudly as the
  /// device that had filed it, and the playlist came back to the root.
  static Future<Map<String, dynamic>> _localOrganisation() async {
    final db = LocalDb.instance;
    final folders = await db.getAllPlaylistFolders();
    final assign = <String, dynamic>{};

    // Local playlists are addressed by their ACCOUNT id: the local id means
    // nothing on another device.
    for (final pl in await db.getPlaylists()) {
      final sid = pl.serverId;
      if (sid == null || sid.isEmpty) continue;
      assign[sid] = {'folder': pl.folderId, 'at': pl.folderChangedAt};
    }
    // Saved server playlists are already addressed by their own uuid.
    for (final item in await db.getLibraryItems(type: 'playlist')) {
      assign[item.refId] = {
        'folder': item.folderId,
        'at': item.folderChangedAt,
      };
    }

    return {
      'folders': [
        for (final f in folders)
          {'id': f.id, 'name': f.name, 'parent': f.parentId},
      ],
      'assign': assign,
    };
  }

  /// (folder, decidedAt) of one assignment, tolerating the first shape shipped
  /// (a bare folder id or null, with no timestamp).
  static (String?, int) _readAssign(dynamic v) {
    if (v is Map) {
      return (v['folder'] as String?, (v['at'] as num?)?.toInt() ?? 0);
    }
    return (v as String?, 0);
  }

  /// Merges two organisations. Folders are unioned (a folder is never implicitly
  /// deleted). For an assignment, the **most recent decision wins**, whichever
  /// device made it; ties go to the local one. What the other device organised
  /// and this one never touched is preserved untouched — losing another
  /// device's whole tree because a single key is shared is exactly what must
  /// not happen.
  static Map<String, dynamic> _mergeOrganisation(
      dynamic remote, Map<String, dynamic> local) {
    final folders = <String, Map<String, dynamic>>{};
    final assign = <String, Map<String, dynamic>>{};

    void ingest(dynamic src, {required bool isLocal}) {
      if (src is! Map) return;
      final fs = src['folders'];
      if (fs is List) {
        for (final f in fs) {
          if (f is Map && f['id'] is String) {
            folders[f['id'] as String] = {
              'id':     f['id'],
              'name':   f['name'],
              'parent': f['parent'],
            };
          }
        }
      }
      final a = src['assign'];
      if (a is! Map) return;
      a.forEach((k, v) {
        if (k is! String) return;
        final (folder, at) = _readAssign(v);
        final existing = assign[k];
        if (existing != null) {
          final prevAt = (existing['at'] as num?)?.toInt() ?? 0;
          if (at < prevAt || (at == prevAt && !isLocal)) return;
        }
        assign[k] = {'folder': folder, 'at': at};
      });
    }

    ingest(remote, isLocal: false);
    ingest(local,  isLocal: true);
    return {'folders': folders.values.toList(), 'assign': assign};
  }

  /// Applies a merged organisation to this device: creates the folders it does
  /// not have (same ids everywhere) and files each playlist it knows.
  static Future<void> _applyOrganisation(Map<String, dynamic> org) async {
    final db = LocalDb.instance;
    final fs = org['folders'];
    if (fs is List) {
      // Parents first, so a child never references a folder that is not there
      // yet — the tree can arrive in any order.
      final byId = <String, Map>{};
      for (final f in fs) {
        if (f is Map && f['id'] is String) byId[f['id'] as String] = f;
      }
      final done = <String>{};
      Future<void> insert(String id) async {
        if (!byId.containsKey(id) || done.contains(id)) return;
        done.add(id);
        final f = byId[id]!;
        final parent = f['parent'] as String?;
        if (parent != null) await insert(parent);
        await db.upsertPlaylistFolder(id, (f['name'] as String?) ?? '?', parent);
      }
      for (final id in byId.keys.toList()) {
        await insert(id);
      }
    }

    final assign = org['assign'];
    if (assign is! Map) return;

    // The decision's own timestamp is written back, NOT "now": applying a move
    // is not making one, and dating it now would make this device win the next
    // merge with a decision it merely received.
    for (final pl in await db.getPlaylists()) {
      final sid = pl.serverId;
      if (sid == null || !assign.containsKey(sid)) continue;
      final (folderId, at) = _readAssign(assign[sid]);
      if (folderId != pl.folderId || at != pl.folderChangedAt) {
        await db.movePlaylistToFolder(pl.id, folderId, changedAt: at);
      }
    }
    for (final item in await db.getLibraryItems(type: 'playlist')) {
      if (!assign.containsKey(item.refId)) continue;
      final (folderId, at) = _readAssign(assign[item.refId]);
      if (folderId != item.folderId || at != item.folderChangedAt) {
        await db.setLibraryItemFolder('playlist', item.refId, folderId,
            changedAt: at);
      }
    }
  }

  /// Pushes this device's organisation and applies what the account holds.
  /// Optimistic concurrency: the write carries the `updated_at` we read, and a
  /// conflict comes back as a RESULT with the current value (never as an
  /// error — PostgREST would replay a 40001 forever), which we merge and
  /// rewrite once.
  /// [state] is the client-state map already fetched by the caller — folders
  /// and favourites live in the same space, so ONE read serves both instead of
  /// one call per key on every sync.
  static Future<void> syncOrganisation(
      {Map<String, (dynamic, DateTime?)>? state}) async {
    if (!UserSettings.instance.hasAuthToken) return;

    final fetched =
        state ?? await RewampDb.getUserState(keys: const [_kFoldersKey]);
    final (remote, updatedAt) = fetched[_kFoldersKey] ?? (null, null);

    final local = await _localOrganisation();
    var merged = _mergeOrganisation(remote, local);

    // Writing a key that already holds this exact value is pure traffic — and
    // it happened on EVERY sync, since the merge of unchanged data is equal to
    // what is already there.
    if (remote != null && sameJson(remote, merged)) {
      await _applyOrganisation(merged);
      return;
    }

    final conflict =
        await RewampDb.setUserState(_kFoldersKey, merged,
            ifUnmodifiedSince: updatedAt);
    if (conflict != null) {
      // Someone else wrote in between: merge on top of THEIR value and retry
      // once. A second conflict is left alone — the next sync will settle it.
      merged = _mergeOrganisation(conflict.$1, local);
      await RewampDb.setUserState(_kFoldersKey, merged,
          ifUnmodifiedSince: conflict.$2);
    }

    await _applyOrganisation(merged);
  }

  /// Brings down the playlists the user put in their library on another device
  /// (server migration 178), and pushes the ones this device knows about.
  /// Returns how many were added locally.
  static Future<int> syncLibraryPlaylists() async {
    if (!UserSettings.instance.hasAuthToken) return 0;

    final db = LocalDb.instance;
    // Un geste encore en attente de livraison interdit d'appliquer l'état du
    // compte: il est plus ancien que ce geste, par construction.
    final settled = await db.pendingSyncCount() == 0;
    final localItems = await db.getLibraryItems(type: 'playlist');
    final localIds = {for (final i in localItems) i.refId};

    // TOUTES les lignes du compte, y compris `in_library = false`. La nuance
    // est ce qui distingue « le compte n'en a jamais entendu parler » de « elle
    // en a été RETIRÉE », et sans elle cette passe était add-only dans les deux
    // sens: l'appareil A retirait la playlist, l'appareil B la re-déclarait
    // `value: true` à sa synchro suivante (sa ligne locale existait encore et
    // le compte ne l'avait plus), et A la voyait revenir quelques secondes plus
    // tard. Un retrait ne pouvait jamais gagner contre l'autre appareil.
    final remoteAll = await RewampDb.userPlaylists(inLibrary: null);
    final known     = {for (final pl in remoteAll) pl.id};
    final remote    = [for (final pl in remoteAll) if (pl.inLibrary != false) pl];

    // Declare only what the account has NEVER heard of. Re-declaring every
    // saved playlist on every sync was a write per run for nothing — et
    // re-déclarer celles qu'il a retirées annulait le retrait.
    for (final item in localItems) {
      if (known.contains(item.refId)) continue;
      await RewampDb.setLibrary(
        itemId: item.refId, itemType: 'playlist', value: true);
    }

    // Retirée ailleurs: l'appliquer ici. C'est la moitié qui manquait — la
    // photo d'identités (`_reconcileRemovals`) ne passe que toutes les 12 h.
    if (settled) {
      for (final pl in remoteAll) {
        if (pl.inLibrary != false) continue;
        if (!localIds.contains(pl.id)) continue;
        await db.removeFromLibrary('playlist', pl.id);
      }
    }

    // Author of a playlist saved BEFORE the pen name was stored locally: fill
    // it in once. Only when the row has none and the account has one, so this
    // is a no-op on every later run rather than a write per playlist per sync.
    final localById = {for (final i in localItems) i.refId: i};
    for (final pl in remote) {
      final local = localById[pl.id];
      if (local == null ||
          (pl.authorName ?? '').isEmpty ||
          (local.artist ?? '').isNotEmpty) {
        continue;
      }
      await db.addToLibrary(
        type:       'playlist',
        refId:      pl.id,
        name:       pl.name,
        artworkUrl: pl.coverUrl,
        formatExt:  pl.trackCount > 0 ? '${pl.trackCount}' : null,
        artist:     pl.authorName,
      );
    }

    var added = 0;
    for (final pl in remote) {
      if (localIds.contains(pl.id)) continue;
      await db.addToLibrary(
        type:       'playlist',
        refId:      pl.id,
        name:       pl.name,
        artworkUrl: pl.coverUrl,
        // The saved-playlist row stashes its entry count in format_ext (a
        // playlist has no format) — see LibraryItem.playlistCount.
        formatExt:  pl.trackCount > 0 ? '${pl.trackCount}' : null,
        // …and the author's pen name in `artist`, so the library list can
        // credit a published user playlist without a round-trip. Empty on the
        // server's own playlists, which have no author.
        artist:     pl.authorName,
      );
      added++;
    }
    return added;
  }

  /// Forgets the account copy: deletes it server-side and unlinks the local
  /// playlist, which stays untouched.
  static Future<void> unlink(UserPlaylist playlist) async {
    final serverId = playlist.serverId;
    if (serverId == null || serverId.isEmpty) return;
    try {
      await RewampDb.deletePlaylist(serverId);
    } catch (e) {
      // Already gone server-side (another device deleted it) — unlink anyway.
      debugPrint('[PlaylistSync] delete $serverId failed: $e');
    }
    await LocalDb.instance.setPlaylistServerLink(playlist.id, null);
  }
}
