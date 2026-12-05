import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import 'player_controller.dart';
import 'rewamp_db.dart';
import 'user_settings.dart';

/// « En direct »: combien de personnes ont Rewamp ouvert, et combien écoutent
/// (mig serveur 306; même contrat que `webapp/live.js`).
///
/// Un battement `live_ping` toutes les 60 s tant que l'app est au premier plan
/// OU qu'elle joue (musique en fond), avec le morceau en cours si le réglage
/// « Montrer mes écoutes » le permet. Un changement de piste bat plus tôt, mais
/// jamais plus d'une fois par [_minGap]: un zapping rapide ne bat pas à chaque
/// piste. L'identifiant est tiré au hasard à chaque lancement et n'est lié à
/// aucun compte; le serveur l'oublie 150 s après le dernier battement.
///
/// ⚠️ Un 404 = le serveur n'a pas la fonction: tout s'éteint pour la session
/// (pastille masquée, plus aucun appel), comme sur le web.
class LiveService extends ChangeNotifier with WidgetsBindingObserver {
  LiveService._();
  static final instance = LiveService._();

  static const _period = Duration(seconds: 60);
  static const _minGap = Duration(seconds: 5);

  final String _sid = _randomUuid();

  /// L'identifiant de présence de cette instance — aussi passé à `live_feed`,
  /// pour que le serveur ne nous montre pas notre propre écoute.
  String get sid => _sid;

  /// Vrai quand le dernier battement a annoncé un morceau: nous comptons
  /// alors parmi les « en écoute » — que `live_feed` ne nous montre pas.
  bool get announcing => _lastSent != null;

  /// Le morceau annoncé par le dernier battement (`uuid` / `uuid#N`), null si
  /// aucun.
  String? get announced => _lastSent;
  PlayerController? _player;
  Timer? _timer;
  bool _off = false;
  bool _foreground = true;
  DateTime _lastAt = DateTime.fromMillisecondsSinceEpoch(0);
  String? _lastSent;
  bool _started = false;

  /// Comptes du dernier battement, null tant qu'aucun n'a répondu (ou si le
  /// serveur n'a pas la fonction).
  LiveCounts? counts;

  /// Faux quand le serveur ne connaît pas « En direct » (404).
  bool get available => !_off;

  void start(PlayerController player) {
    if (_started) return;
    _started = true;
    _player = player;
    WidgetsBinding.instance.addObserver(this);
    player.stateChanges.addListener(_onPlayerChanged);
    UserSettings.instance.addListener(_onPlayerChanged);
    _ping();
  }

  String? _songNow() => UserSettings.instance.shareListening
      ? _player?.liveSongId
      : null;

  void _onPlayerChanged() {
    if (_off || _songNow() == _lastSent) return;
    final wait = _minGap - DateTime.now().difference(_lastAt);
    _schedule(wait.isNegative ? Duration.zero : wait);
  }

  void _schedule(Duration d) {
    _timer?.cancel();
    _timer = Timer(d, _ping);
  }

  Future<void> _ping() async {
    _timer?.cancel();
    if (_off) return;
    _schedule(_period);
    final song = _songNow();
    // En fond et muet: on se tait, le serveur nous oublie.
    if (!_foreground && song == null && !(_player?.isPlaying ?? false)) return;
    _lastSent = song;
    _lastAt = DateTime.now();
    try {
      final c = await RewampDb.livePing(_sid, song);
      if (c != null) {
        counts = c;
        notifyListeners();
      }
    } on RewampRpcException catch (e) {
      if (e.statusCode == 404) {
        _off = true;
        _timer?.cancel();
        counts = null;
        notifyListeners();
      }
    } catch (_) {/* réseau: le prochain battement réessaie */}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final fg = state == AppLifecycleState.resumed;
    if (fg == _foreground) return;
    _foreground = fg;
    if (fg) _ping();
  }

  static String _randomUuid() {
    final r = Random.secure();
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
        '${h.substring(16, 20)}-${h.substring(20)}';
  }
}
