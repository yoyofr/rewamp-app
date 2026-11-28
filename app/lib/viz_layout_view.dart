import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:rewamp_audio/rewamp_audio.dart';

import 'viz_gl_ownership.dart';
import 'viz_layout.dart';
import 'viz_platform_view.dart';

/// Numéro de mode du greffon pour un nom de `VizEffect` (voir
/// `rewamp_viz_set_layout`). Null = inconnu du moteur.
int? vizPluginMode(String effectName) => const {
      'stereo': 0,
      'voices': 1,
      'notes': 2,
      'projectm': 3,
      'patterns': 4,
      'spectrum': 5,
      'piano': 6,
    }[effectName];

/// Les modes acceptés dans une disposition: les sept, depuis que chaque
/// moteur dessine dans la cible courante (`rewamp_gl_bind_target`).
const kVizTileReadyModes = {
  'stereo', 'spectrum', 'voices', 'notes', 'piano', 'patterns', 'projectm',
};

/// Disposition de DÉVELOPPEMENT, tant qu'aucun geste ne la pose:
/// `REWAMP_VIZ_LAYOUT=stereo:1,spectrum:2 flutter run -d macos`.
/// Null hors debug, sans la variable, ou si la chaîne n'est pas valide.
final VizLayout? kDevVizLayout = () {
  if (kReleaseMode || kIsWeb) return null;
  final l = VizLayout.decode(
      Platform.environment['REWAMP_VIZ_LAYOUT'], kVizTileReadyModes);
  return (l == null || l.isSingle) ? null : l;
}();

/// Hôte d'une disposition à plusieurs tuiles: UNE texture, UN ticker, le
/// moteur compose toutes les tuiles et publie une image
/// (`rewamp_viz_render_layout`). Même plomberie d'affichage que les widgets
/// par mode. Étape 1: aucun geste.
class VizLayoutView extends StatefulWidget {
  final RewampAudio audio;
  final VizLayout layout;
  final double height;
  final bool fillHeight;

  /// Le widget de mode « hébergé » d'une tuile (`VizEffect.name`): il porte
  /// réglages, gestes et habillages; ni texture ni rendu.
  final Widget Function(String mode) tileBuilder;

  /// Une tuile vient d'être touchée (`VizEffect.name`). Observé par un
  /// `Listener`: n'entre dans aucune arène, les gestes du mode restent à lui.
  final void Function(String mode)? onActivate;

  /// Opacité du liseré de la tuile active (la première): le sélecteur y passe
  /// l'animation de ses contrôles — visible avec eux, jamais en permanence.
  final Animation<double>? activeReveal;

  const VizLayoutView({
    super.key,
    required this.audio,
    required this.layout,
    required this.tileBuilder,
    this.onActivate,
    this.activeReveal,
    this.height = 160,
    this.fillHeight = false,
  });

  @override
  State<VizLayoutView> createState() => _VizLayoutViewState();
}

class _VizLayoutViewState extends State<VizLayoutView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  int _gpuTextureId = -1;
  Size _gpuSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _pushLayout();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didUpdateWidget(VizLayoutView old) {
    super.didUpdateWidget(old);
    if (old.layout != widget.layout) {
      _pushLayout();
      // Un mode entrant doit être initialisé: le register est idempotent
      // (contexte et texture survivent).
      if (_gpuTextureId >= 0) {
        widget.audio.vizLayoutRegister(
            _gpuSize.width.toInt(), _gpuSize.height.toInt());
      }
    }
  }

  void _pushLayout() {
    final modes = <int>[], zones = <int>[];
    for (final t in widget.layout.tiles) {
      final m = vizPluginMode(t.mode);
      if (m == null) continue;
      modes.add(m);
      zones.add(t.zone);
    }
    widget.audio.vizSetLayout(modes, zones);
  }

  void _onTick(Duration elapsed) {
    if (!widget.audio.vizFrameDue) return;
    if (_gpuTextureId < 0) return;
    // L'horloge de la tête de lecture lissée (notation, piano, motifs): le
    // timestamp de la FRAME, le même pour toutes les tuiles de l'image.
    widget.audio.vizSetFrameTime(elapsed.inMicroseconds / 1e6);
    widget.audio.vizLayoutRenderAndNotify();
  }

  void _initGpu(Size size) {
    if (!mounted) return;
    if (size == _gpuSize && _gpuTextureId >= 0) return;
    if (_gpuTextureId >= 0) {
      widget.audio.vizResizeRegister(size.width.toInt(), size.height.toInt());
      _gpuSize = size;
      return;
    }
    final id =
        widget.audio.vizLayoutRegister(size.width.toInt(), size.height.toInt());
    if (id >= 0) {
      setState(() {
        _gpuTextureId = id;
        _gpuSize = size;
      });
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    if (_gpuTextureId >= 0 && !kVizGlOwnedBySelector) {
      widget.audio.vizUnregister();
    }
    super.dispose();
  }

  /// Les widgets de mode, chacun sur SA tuile. Les rectangles sont ceux du
  /// moteur (`VizLayout.rectOf` = `layout_zone_rect`), au pixel près.
  List<Widget> _tiles(int w, int h) => [
        for (final t in widget.layout.tiles)
          () {
            final r = VizLayout.rectOf(t.zone, w, h);
            return Positioned(
              key: ValueKey(t.mode),
              left: r.x.toDouble(),
              top: r.y.toDouble(),
              width: r.w.toDouble(),
              height: r.h.toDouble(),
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: (_) => widget.onActivate?.call(t.mode),
                child: ClipRect(child: widget.tileBuilder(t.mode)),
              ),
            );
          }(),
      ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, constraints) {
      final w = constraints.maxWidth.toInt();
      final h = constraints.maxHeight.toInt();
      final android = !kIsWeb &&
          Platform.isAndroid &&
          widget.audio.vizGpuAvailable &&
          !kVizForceTextureOnAndroid;
      if (!android && w > 0 && h > 0) {
        WidgetsBinding.instance.addPostFrameCallback(
            (_) => _initGpu(Size(w.toDouble(), h.toDouble())));
      }
      final Widget surface = android
          ? const RewampVizPlatformView(mode: 100)
          : (_gpuTextureId >= 0
              ? Texture(textureId: _gpuTextureId)
              : const SizedBox.expand());
      return SizedBox(
        width: double.infinity,
        height: widget.fillHeight ? double.infinity : widget.height,
        child: Stack(children: [
          Positioned.fill(child: surface),
          if (w > 0 && h > 0) ..._tiles(w, h),
          if (w > 0 && h > 0 && widget.activeReveal != null)
            () {
              final r = VizLayout.rectOf(widget.layout.tiles.first.zone, w, h);
              return Positioned(
                left: r.x.toDouble(),
                top: r.y.toDouble(),
                width: r.w.toDouble(),
                height: r.h.toDouble(),
                child: IgnorePointer(
                  child: FadeTransition(
                    opacity: widget.activeReveal!,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.9),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }(),
        ]),
      );
    });
  }
}
