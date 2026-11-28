import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'client_info.dart';
import 'rewamp_db.dart';
import 'user_settings.dart';

/// « Reprendre sur cet appareil »: la file en cours voyage par le COMPTE, pour
/// reprendre ici ce qu'on écoutait sur le web ou un autre appareil.
///
/// Stockage: `user_state`, clé `sessions` (mig serveur 178 — rien à ajouter au
/// serveur). MÊME format que le web (`webapp/handoff.js`, qui le documente):
///
///     { v: 1, devices: { <id>: { name, kind, at, cur, pos, title, artist, art,
///                                items: [{ s, i?, r? }], e? } } }
///
/// `s` uuid catalogue · `i` VRAI index de sous-chanson · `r` RANG d'entrée d'un
/// conteneur à tracklist (deux grandeurs distinctes, jamais interchangeables) ·
/// `e` entrée en cours dans l'élément `cur` (le web tient un fichier à
/// plusieurs entrées pour UN élément). Les fichiers locaux ne voyagent pas.
///
/// ⚠️ Seul ce qui JOUE est publié: la file restaurée en pause au lancement
/// n'est pas une écoute, et la publier daterait cet appareil d'aujourd'hui —
/// ce qui masquerait la session plus récente d'un autre, celle qu'on veut
/// justement proposer.
class HandoffItem {
  final String songId;
  final int? subsong;
  final int? rank;
  const HandoffItem(this.songId, {this.subsong, this.rank});

  Map<String, Object?> toJson() => {
        's': songId,
        if (subsong != null) 'i': subsong,
        if (rank != null) 'r': rank,
      };

  static HandoffItem? fromJson(Object? j) {
    if (j is! Map || j['s'] is! String) return null;
    return HandoffItem(j['s'] as String,
        subsong: (j['i'] as num?)?.toInt(), rank: (j['r'] as num?)?.toInt());
  }
}

class HandoffSession {
  final String id;
  final String name;
  final String kind;
  final int atMs;
  final int cur;
  final int posS;
  final int? entry;
  final String title;
  final String artist;
  final String? art;
  final List<HandoffItem> items;
  const HandoffSession({
    required this.id,
    required this.name,
    required this.kind,
    required this.atMs,
    required this.cur,
    required this.posS,
    this.entry,
    this.title = '',
    this.artist = '',
    this.art,
    required this.items,
  });

  Map<String, Object?> toJson() => {
        'name': name,
        'kind': kind,
        'at': atMs,
        'cur': cur,
        'pos': posS,
        if (entry != null) 'e': entry,
        'title': title,
        'artist': artist,
        if (art != null) 'art': art,
        'items': [for (final it in items) it.toJson()],
      };

  static HandoffSession? fromJson(String id, Object? j) {
    if (j is! Map) return null;
    final items = [
      for (final it in (j['items'] as List? ?? const []))
        if (HandoffItem.fromJson(it) case final x?) x,
    ];
    if (items.isEmpty) return null;
    return HandoffSession(
      id: id,
      name: (j['name'] as String?) ?? '',
      kind: (j['kind'] as String?) ?? '',
      atMs: (j['at'] as num?)?.toInt() ?? 0,
      cur: ((j['cur'] as num?)?.toInt() ?? 0).clamp(0, items.length - 1),
      posS: (j['pos'] as num?)?.toInt() ?? 0,
      entry: (j['e'] as num?)?.toInt(),
      title: (j['title'] as String?) ?? '',
      artist: (j['artist'] as String?) ?? '',
      art: j['art'] as String?,
      items: items,
    );
  }
}

/// Une identité de file (`uuid`, `uuid#rang`, ou uuid + sous-chanson résolue)
/// → élément de session. Null sans identité catalogue (fichier local).
HandoffItem? handoffItemFor(String? onlineId,
    {int subsongIdx = 0, bool resolvedSubsong = false}) {
  final base = catalogueSongId(onlineId);
  if (base == null || onlineId == null) return null;
  final hash = onlineId.indexOf('#');
  if (hash >= 0) {
    final rank = int.tryParse(onlineId.substring(hash + 1));
    return HandoffItem(base, rank: rank);
  }
  return HandoffItem(base,
      subsong: (resolvedSubsong || subsongIdx > 0) ? subsongIdx : null);
}

const kHandoffMaxItems = 100;
const kHandoffMaxDevices = 6;
const kHandoffMaxAge = Duration(days: 7);

/// La valeur à écrire: [base] (ce que le serveur porte) avec NOTRE appareil
/// remplacé, bornée aux [kHandoffMaxDevices] plus récents.
Map<String, Object?> mergeHandoff(Object? base, HandoffSession mine) {
  final devices = <String, Object?>{};
  if (base is Map && base['devices'] is Map) {
    (base['devices'] as Map).forEach((k, v) {
      if (k is String && v is Map) devices[k] = v;
    });
  }
  devices[mine.id] = mine.toJson();
  final keep = devices.entries.toList()
    ..sort((a, b) => (((b.value as Map)['at'] as num?) ?? 0)
        .compareTo(((a.value as Map)['at'] as num?) ?? 0));
  return {
    'v': 1,
    'devices': {for (final e in keep.take(kHandoffMaxDevices)) e.key: e.value},
  };
}

/// La session à PROPOSER: celle d'un autre appareil, plus récente que notre
/// propre activité, de moins de [kHandoffMaxAge], et pas déjà écartée.
HandoffSession? pickHandoffOffer(Object? value,
    {required String myId,
    required int myLastAtMs,
    required int nowMs,
    String dismissed = ''}) {
  if (value is! Map || value['devices'] is! Map) return null;
  final devices = value['devices'] as Map;
  final mineAt = max(
      myLastAtMs, ((devices[myId] as Map?)?['at'] as num?)?.toInt() ?? 0);
  HandoffSession? best;
  devices.forEach((k, v) {
    if (k is! String || k == myId) return;
    final s = HandoffSession.fromJson(k, v);
    if (s == null) return;
    if (s.atMs <= mineAt) return;
    if (nowMs - s.atMs > kHandoffMaxAge.inMilliseconds) return;
    if ('${s.id}:${s.atMs}' == dismissed) return;
    if (best == null || s.atMs > best!.atMs) best = s;
  });
  return best;
}

class SessionHandoff extends ChangeNotifier {
  SessionHandoff._();
  static final instance = SessionHandoff._();

  static const _key = 'sessions';
  static const _kDevice = 'handoff.device_id';
  static const _kDismissed = 'handoff.dismissed';
  static const _minGap = Duration(seconds: 10);

  /// La session proposée, null s'il n'y en a pas.
  HandoffSession? offer;

  /// Posé par AppShell: l'instantané de la file qui JOUE (null = rien à
  /// publier), et la reconstruction d'une session ici.
  HandoffSession? Function(String deviceId, String deviceName)? snapshot;
  Future<bool> Function(HandoffSession)? resumer;

  SharedPreferences? _prefs;
  Object? _value;
  DateTime? _serverAt;
  DateTime _lastPublish = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastCheck = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _timer;

  Future<SharedPreferences> get _p async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<String> _deviceId() async {
    final p = await _p;
    var id = p.getString(_kDevice);
    if (id == null) {
      final r = Random.secure();
      id = List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'))
          .join();
      await p.setString(_kDevice, id);
    }
    return id;
  }

  Future<String> _deviceName() async {
    await ClientInfo.instance.ensureLoaded();
    final ci = ClientInfo.instance;
    return ci.osName ?? 'Rewamp';
  }

  /// Publie bientôt (regroupe les rafales: changement de piste, pause).
  void publishSoon([Duration delay = const Duration(seconds: 3)]) {
    _timer?.cancel();
    _timer = Timer(delay, publish);
  }

  Future<void> publish() async {
    _timer?.cancel();
    if (!UserSettings.instance.hasAuthToken) return;
    final wait = _minGap - DateTime.now().difference(_lastPublish);
    if (!wait.isNegative) {
      _timer = Timer(wait, publish);
      return;
    }
    final build = snapshot;
    if (build == null) return;
    try {
      final mine = build(await _deviceId(), await _deviceName());
      if (mine == null) return;
      _lastPublish = DateTime.now();
      if (_value == null) await _read();
      for (var attempt = 0; attempt < 2; attempt++) {
        final next = mergeHandoff(_value, mine);
        final conflict = await RewampDb.setUserState(_key, next,
            ifUnmodifiedSince: _serverAt);
        if (conflict == null) {
          // L'horodatage serveur de NOTRE écriture n'est pas rendu: l'état
          // est relu au prochain passage plutôt que deviné.
          _serverAt = null;
          _value = null;
          break;
        }
        _value = conflict.$1;
        _serverAt = conflict.$2;
      }
    } catch (e) {
      debugPrint('[Handoff] publish failed: $e');
    }
  }

  Future<void> _read() async {
    final m = await RewampDb.getUserState(keys: const [_key]);
    _value = m[_key]?.$1;
    _serverAt = m[_key]?.$2;
  }

  /// Cherche une session à proposer (au lancement, au retour au premier plan).
  Future<void> check({bool force = false}) async {
    if (!UserSettings.instance.hasAuthToken) {
      _setOffer(null);
      return;
    }
    if (!force &&
        DateTime.now().difference(_lastCheck) < const Duration(seconds: 30)) {
      return;
    }
    _lastCheck = DateTime.now();
    try {
      await _read();
      final p = await _p;
      _setOffer(pickHandoffOffer(_value,
          myId: await _deviceId(),
          myLastAtMs: _lastPublish.millisecondsSinceEpoch,
          nowMs: DateTime.now().millisecondsSinceEpoch,
          dismissed: p.getString(_kDismissed) ?? ''));
    } catch (e) {
      debugPrint('[Handoff] check failed: $e');
    }
  }

  Future<void> dismiss() async {
    final o = offer;
    if (o == null) return;
    _setOffer(null);
    (await _p).setString(_kDismissed, '${o.id}:${o.atMs}');
  }

  /// Reconstruit la session proposée ici. Faux si plus rien n'en est jouable.
  Future<bool> resume() async {
    final o = offer;
    final run = resumer;
    if (o == null || run == null) return false;
    await dismiss();
    return run(o);
  }

  void _setOffer(HandoffSession? s) {
    if (identical(offer, s) || (offer == null && s == null)) return;
    offer = s;
    notifyListeners();
  }
}
