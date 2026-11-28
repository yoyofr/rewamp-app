import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import 'splash_intro.dart';

/// DEV — the launch-intro test bench. Started with
///
///     REWAMP_SPLASH_LAB=1 flutter run -d macos
///
/// (desktop: the tool hands its environment to the executable) or, where the
/// environment does not reach the app (iOS, Android),
///
///     flutter run --dart-define=REWAMP_SPLASH_LAB=1
///
/// Instead of one random intro, the app opens on a grid with one button per
/// registered effect. A button plays that effect over the real app exactly as
/// a launch would, then the grid comes back — to compare, replay and tune
/// without relaunching. « Close » leaves the bench for the app.
bool get splashLabRequested {
  // A String, not bool.fromEnvironment: that one is true for the literal
  // "true" only, so `--dart-define=REWAMP_SPLASH_LAB=1` read as false.
  const d = String.fromEnvironment('REWAMP_SPLASH_LAB');
  if (d.isNotEmpty && d != '0' && d != 'false') return true;
  try {
    final v = Platform.environment['REWAMP_SPLASH_LAB'];
    return v != null && v.isNotEmpty && v != '0';
  } catch (_) {
    return false; // no environment on this platform
  }
}

/// `shaders/splash_fx_copper.frag` → `copper`.
String splashEffectName(SplashEffect e) => e.asset
    .split('/')
    .last
    .replaceFirst('splash_fx_', '')
    .replaceFirst('.frag', '');

/// The grid: one button per effect of [kSplashEffects], in registration order
/// (the order of the hidden launch grid).
class SplashLabGrid extends StatelessWidget {
  final ValueChanged<SplashEffect> onPick;
  final VoidCallback onClose;

  /// The effect played last, highlighted so a replay is one obvious tap.
  final SplashEffect? last;

  const SplashLabGrid(
      {super.key, required this.onPick, required this.onClose, this.last});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: kSplashBg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(
                  child: Text('Splash lab · ${kSplashEffects.length} effects',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: Colors.white)),
                ),
                TextButton.icon(
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                  label: const Text('Close'),
                ),
              ]),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.extent(
                  maxCrossAxisExtent: 200,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.4,
                  children: [
                    for (var i = 0; i < kSplashEffects.length; i++)
                      _button(kSplashEffects[i], i),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(SplashEffect e, int i) {
    final label = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${i + 1} · ${splashEffectName(e)}',
            overflow: TextOverflow.ellipsis),
        Text('${(e.duration.inMilliseconds / 1000).toStringAsFixed(1)} s',
            style: const TextStyle(fontSize: 11)),
      ],
    );
    return identical(e, last)
        ? FilledButton(onPressed: () => onPick(e), child: label)
        : FilledButton.tonal(onPressed: () => onPick(e), child: label);
  }
}
