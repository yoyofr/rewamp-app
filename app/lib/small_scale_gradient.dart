import 'package:flutter/widgets.dart';

/// Draws [child] (a box painted with a gradient) at a SMALL size, shortest
/// side [side] units, scaled up to fill the space it is given.
///
/// Impeller's SDF renderer (Linux since Flutter 3.50) computes the gradient
/// parameter in mediump from the shape's LOCAL coordinates. On GPUs that run
/// mediump at fp16 (AMD under Mesa: the Steam Deck) a distance squared past
/// 256 units overflows and a falloff becomes a hard-edged flat disc
/// (flutter/flutter#196865; fixed upstream by #196997, which 3.50.x does not
/// have). Drawn in a box whose diagonal stays under 256 units (up to a 5:1
/// aspect ratio at the default 48) and scaled by a transform, the local
/// coordinates never get there, on any screen. The gradient is still evaluated
/// per DEVICE pixel, so nothing is lost in sharpness, and a uniform scale keeps
/// the geometry (Alignment centres, radius on the shortest side). Harmless
/// where mediump is 32-bit.
///
/// TODO(flutter 3.53): once the stable Flutter includes flutter/flutter#196997
/// (in 3.52.0-0.1.pre, not in 3.50.x or 3.51.x), this wrapper is no longer
/// needed: check the Steam Deck, then remove it or leave it (it is inert).
///
/// Only for a child whose painting is purely RELATIVE to its box (a gradient
/// decoration): anything with an absolute size (text, borders, shadows) would
/// be scaled with it.
class SmallScaleGradient extends StatelessWidget {
  const SmallScaleGradient({super.key, required this.child, this.side = 48});

  final Widget child;
  final double side;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth, h = c.maxHeight;
      if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) return child;
      final s = side / (w < h ? w : h);
      return FittedBox(
        fit: BoxFit.fill,
        child: SizedBox(width: w * s, height: h * s, child: child),
      );
    });
  }
}
