import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'viz_layout.dart';

/// Un déplacement de tuile en cours (docs/viz_layout_plan.md, étape 2).
///
/// [zone] null = le doigt est sorti de la vue: relâcher RETIRE le mode.
class VizLayoutDrag {
  /// `VizEffect.name` du visualiseur déplacé (ou ajouté).
  final String mode;

  /// Position du doigt, dans le repère de la vue.
  final Offset position;

  /// Zone visée ([VizLayout.nearestZone]), ou null hors de la vue.
  final int? zone;

  /// Ce que relâcher ICI donnerait. Null = rien ne changerait.
  final VizLayout? preview;

  const VizLayoutDrag({
    required this.mode,
    required this.position,
    required this.zone,
    required this.preview,
  });
}

/// Retour visuel d'un déplacement, au-dessus de la texture — un seul code pour
/// toutes les plateformes, PlatformView Android comprise:
///  - la zone visée: damier qui défile vers elle + bord arc-en-ciel (Modizer);
///  - le RÉSULTAT: le contour et l'icône de chaque tuile telle qu'elle serait
///    après le relâcher — on voit qui se réduit et qui s'échange avant de
///    lâcher;
///  - une pastille sous le doigt, rouge avec une corbeille quand relâcher
///    retirerait le visualiseur.
class VizLayoutDragOverlay extends StatefulWidget {
  final VizLayoutDrag drag;
  final Widget Function(String mode, double size, Color color) iconOf;

  const VizLayoutDragOverlay({
    super.key,
    required this.drag,
    required this.iconOf,
  });

  @override
  State<VizLayoutDragOverlay> createState() => _VizLayoutDragOverlayState();
}

class _VizLayoutDragOverlayState extends State<VizLayoutDragOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _phase = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  @override
  void dispose() {
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.drag;
    final removing = d.zone == null;
    return LayoutBuilder(builder: (ctx, c) {
      final w = c.maxWidth.toInt(), h = c.maxHeight.toInt();
      if (w <= 0 || h <= 0) return const SizedBox.shrink();
      final preview = d.preview;
      Rect rectOf(int zone) {
        final r = VizLayout.rectOf(zone, w, h);
        return Rect.fromLTWH(
            r.x.toDouble(), r.y.toDouble(), r.w.toDouble(), r.h.toDouble());
      }

      final target = (!removing && preview != null)
          ? rectOf(preview.tileOf(d.mode)?.zone ?? d.zone!)
          : null;
      return Stack(clipBehavior: Clip.none, children: [
        // Voile: ce qui est dessous devient le fond de l'aperçu.
        const Positioned.fill(child: ColoredBox(color: Color(0x66000000))),
        if (target != null)
          Positioned.fill(
            child: CustomPaint(
              painter: _TargetPainter(
                rect: target,
                zone: d.zone!,
                phase: _phase,
              ),
            ),
          ),
        if (preview != null)
          for (final t in preview.tiles)
            Positioned.fromRect(
              rect: rectOf(t.zone).deflate(1),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0x8CFFFFFF)),
                ),
                child: Center(
                  child: widget.iconOf(
                    t.mode,
                    t.mode == d.mode ? 40 : 28,
                    t.mode == d.mode
                        ? Colors.white
                        : const Color(0xB3FFFFFF),
                  ),
                ),
              ),
            ),
        // Pastille sous le doigt, décalée vers le haut pour rester visible.
        Positioned(
          left: d.position.dx - 26,
          top: d.position.dy - 78,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: removing
                  ? const Color(0xE6C62828)
                  : const Color(0xE6202024),
              border: Border.all(color: Colors.white70, width: 1.5),
              boxShadow: const [
                BoxShadow(color: Color(0x80000000), blurRadius: 10),
              ],
            ),
            child: Center(
              child: removing
                  ? const Icon(Icons.delete_outline,
                      color: Colors.white, size: 26)
                  : widget.iconOf(d.mode, 24, Colors.white),
            ),
          ),
        ),
      ]);
    });
  }
}

/// Damier qui défile vers la zone + bord arc-en-ciel qui tourne.
class _TargetPainter extends CustomPainter {
  final Rect rect;
  final int zone;
  final Animation<double> phase;

  _TargetPainter({required this.rect, required this.zone, required this.phase})
      : super(repaint: phase);

  // Direction du défilement: du centre de la vue vers celui de la zone
  // (y vers le bas). Plein écran: aucune, le damier « respire ».
  static const _dirs = <Offset>[
    Offset.zero,
    Offset(-1, 0), Offset(1, 0), Offset(0, 1), Offset(0, -1),
    Offset(-1, 1), Offset(1, 1), Offset(-1, -1), Offset(1, -1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = phase.value;
    canvas.save();
    canvas.clipRect(rect);
    const cell = 28.0;
    final dir = _dirs[zone];
    var scale = 1.0;
    var shift = Offset.zero;
    if (dir == Offset.zero) {
      scale = 1.0 + 0.25 * math.sin(t * 2 * math.pi);
    } else {
      // Deux cases par tour: le motif se retrouve à l'identique, sans saut.
      shift = dir * (t * 2 * cell);
    }
    final c = rect.center;
    canvas.translate(c.dx, c.dy);
    canvas.scale(scale);
    canvas.translate(shift.dx % (2 * cell), shift.dy % (2 * cell));
    final paint = Paint()..color = const Color(0x2EFFFFFF);
    final nx = (rect.width / cell / scale).ceil() ~/ 2 + 3;
    final ny = (rect.height / cell / scale).ceil() ~/ 2 + 3;
    for (var iy = -ny; iy < ny; iy++) {
      for (var ix = -nx; ix < nx; ix++) {
        if ((ix + iy) & 1 != 0) continue;
        canvas.drawRect(
            Rect.fromLTWH(ix * cell, iy * cell, cell, cell), paint);
      }
    }
    canvas.restore();

    const colors = <Color>[
      Color(0xFFFF3B30), Color(0xFFFF9500), Color(0xFFFFCC00),
      Color(0xFF34C759), Color(0xFF32ADE6), Color(0xFF5856D6),
      Color(0xFFFF2D55), Color(0xFFFF3B30),
    ];
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..shader = SweepGradient(
        colors: colors,
        transform: GradientRotation(t * 2 * math.pi),
      ).createShader(rect);
    canvas.drawRect(rect.deflate(2), border);
  }

  @override
  bool shouldRepaint(_TargetPainter old) =>
      old.rect != rect || old.zone != zone;
}
