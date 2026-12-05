import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Phone-only portrait lock. Tablets and desktops rotate freely; phones are
/// portrait-locked except while a fullscreen visual (viz / video) is active.
class OrientationLock {
  OrientationLock._();

  static bool? _isPhoneMemo;

  /// Android TV (leanback / UI_MODE_TYPE_TELEVISION), lu au natif par
  /// [initTv] avant le premier verrou. Un téléviseur rend souvent en
  /// 960×540 dp: sans ce drapeau il passait pour un téléphone, verrouillé en
  /// portrait, et l'app s'affichait dans une bande verticale (Shield TV).
  static bool isTv = false;

  static Future<void> initTv() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      isTv = await const MethodChannel('rewamp/device')
              .invokeMethod<bool>('isTv') ??
          false;
    } catch (_) {
      isTv = false;
    }
    if (isTv) _isPhoneMemo = false;
  }

  /// Phone = mobile OS + shortest side < 600 dp (the Material tablet cutoff).
  ///
  /// ⚠️ The answer is NOT fixed for the life of the process: a foldable is a
  /// phone closed (iPhone Duo outer display: 466×678 pt) and a tablet open
  /// (inner display: 951×669 pt, landscape). Memoized for the cheap repeated
  /// reads, and re-evaluated on every metrics change (see [_onMetrics]).
  static bool get isPhone {
    final memo = _isPhoneMemo;
    if (memo != null) return memo;
    final now = _measureIsPhone();
    // Metrics not ready yet — don't memoize a guess, retry on the next call.
    if (now == null) return false;
    return _isPhoneMemo = now;
  }

  /// Null = metrics not ready.
  static bool? _measureIsPhone() {
    if (isTv || kIsWeb || !(Platform.isIOS || Platform.isAndroid)) return false;
    final view = ui.PlatformDispatcher.instance.implicitView;
    if (view == null || view.physicalSize.isEmpty) return null;
    // The view AND the display it is on, the larger wins: a portrait-locked
    // scene on a foldable's inner display may be handed a scaled, phone-shaped
    // view, and the display the engine reports may be a stale one (iOS reads
    // the « main » screen, ambiguous on a two-display device).
    var shortestDp = view.physicalSize.shortestSide / view.devicePixelRatio;
    var displayDp = 0.0;
    try {
      final d = view.display;
      if (!d.size.isEmpty && d.devicePixelRatio > 0) {
        displayDp = d.size.shortestSide / d.devicePixelRatio;
      }
    } catch (_) {
      // No display information on this embedder: the view is the answer.
    }
    assert(() {
      final v = view.physicalSize / view.devicePixelRatio;
      debugPrint('[orientation] view=${v.width.round()}x${v.height.round()} '
          'display shortest=${displayDp.round()}');
      return true;
    }());
    if (displayDp > shortestDp) shortestDp = displayDp;
    return shortestDp < 600;
  }

  /// What the app last asked for: [lock] (true) or [unlock] (false). Replayed
  /// when the device changes class under us.
  static bool _wantLocked = true;

  /// What was last sent to the platform. Starts « free »: a device that is
  /// never a phone never hears from us.
  static bool _appliedLock = false;

  /// A foldable's hinge is not closed (iOS 27.1+, pushed by SceneDelegate).
  static bool _hingeOpen = false;
  static const _hinge = MethodChannel('rewamp/hinge');

  static _MetricsObserver? _observer;

  static void _watch() {
    if (_observer != null) return;
    if (kIsWeb || !(Platform.isIOS || Platform.isAndroid)) return;
    WidgetsBinding.instance.addObserver(_observer = _MetricsObserver());
    if (!Platform.isIOS) return;
    _hinge.setMethodCallHandler((call) async {
      if (call.method == 'status') _onHinge(call.arguments);
    });
    // The first update may have left before this handler existed: ask.
    _hinge
        .invokeMethod<Object?>('status')
        .then(_onHinge)
        .catchError((Object _) {});
  }

  /// UIHinge.Status: 0 unknown, 1 closed, 2 partially open, 3 fully open.
  static void _onHinge(Object? status) {
    final open = status == 2 || status == 3;
    assert(() {
      debugPrint('[orientation] hinge status=$status');
      return true;
    }());
    if (open == _hingeOpen) return;
    _hingeOpen = open;
    _apply();
  }

  /// A foldable opened or closed (or the first real metrics arrived).
  static void _onMetrics() {
    final now = _measureIsPhone();
    if (now == null || now == _isPhoneMemo) return;
    _isPhoneMemo = now;
    _apply();
  }

  /// Portrait lock = a phone, hinge closed, and no fullscreen visual.
  ///
  /// ⚠️ Why the HINGE and not only the size. Measured on the iPhone Duo
  /// simulator: a scene that reaches the inner display (951×669, landscape)
  /// while the lock is on is laid out in portrait (669×951) and STAYS there.
  /// Once on that display nothing moves it — widening the mask, a
  /// landscape-only mask, and the explicit request are all refused
  /// (UISceneErrorDomain 101: this windowing mode does not allow programmatic
  /// orientation changes). The size only changes AFTER the scene has landed,
  /// which is too late; the hinge leaves « closed » before. So the lock is
  /// lifted while the scene is still on the outer display.
  static void _apply() {
    final lockNow = _wantLocked && isPhone && !_hingeOpen;
    if (lockNow == _appliedLock) return;
    _appliedLock = lockNow;
    SystemChrome.setPreferredOrientations(
        lockNow ? const [DeviceOrientation.portraitUp] : const []);
  }

  /// Default state: portrait-only on phones, no-op elsewhere.
  static void lock() {
    _wantLocked = true;
    _watch();
    _apply();
  }

  /// Fullscreen visual active: let the phone rotate. Empty list restores the
  /// platform defaults (Info.plist / manifest), which allow landscape.
  static void unlock() {
    _wantLocked = false;
    _watch();
    _apply();
  }
}

class _MetricsObserver with WidgetsBindingObserver {
  @override
  void didChangeMetrics() => OrientationLock._onMetrics();
}
