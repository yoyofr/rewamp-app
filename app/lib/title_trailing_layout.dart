// Une ligne de titre + des pastilles posées PAR-DESSUS, côté fin (accueil:
// « ● N en ligne », blind test du jour). Comme le `Stack` d'avant, la hauteur
// est celle du TITRE seul — aucune ligne ajoutée — mais les pastilles reçoivent
// en largeur maximale ce que le titre laisse LIBRE: une pastille peut alors
// se replier (voir QuizHomeNudge) au lieu de recouvrir le titre.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class TitleTrailingLayout extends MultiChildRenderObjectWidget {
  /// Écart minimal entre la fin du titre et les pastilles.
  final double gap;

  /// Retrait côté fin et côté bas des pastilles (comme le `PositionedDirectional`
  /// qu'il remplace).
  final double end, bottom;

  TitleTrailingLayout({
    super.key,
    required Widget title,
    required Widget trailing,
    this.gap = 8,
    this.end = 12,
    this.bottom = 2,
  }) : super(children: [title, trailing]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleTrailing(gap, end, bottom, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTitleTrailing)
      ..gap = gap
      ..end = end
      ..bottom = bottom
      ..textDirection = Directionality.of(context);
  }
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleTrailing extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  _RenderTitleTrailing(this._gap, this._end, this._bottom, this._dir);

  double _gap, _end, _bottom;
  TextDirection _dir;
  set gap(double v) => _set(_gap != v, () => _gap = v);
  set end(double v) => _set(_end != v, () => _end = v);
  set bottom(double v) => _set(_bottom != v, () => _bottom = v);
  set textDirection(TextDirection v) => _set(_dir != v, () => _dir = v);
  void _set(bool changed, VoidCallback apply) {
    if (!changed) return;
    apply();
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  @override
  void performLayout() {
    final title = firstChild!, trailing = childAfter(title)!;
    final w = constraints.maxWidth;
    // Le titre comme dans un Stack: contraintes LÂCHES, il prend sa largeur
    // naturelle (Padding + Text).
    title.layout(constraints.loosen(), parentUsesSize: true);
    final room = math.max(0.0, w - title.size.width - _gap - _end);
    trailing.layout(
        BoxConstraints(maxWidth: room),
        parentUsesSize: true);
    size = constraints.constrain(Size(w, title.size.height));
    final rtl = _dir == TextDirection.rtl;
    (title.parentData! as _Slot).offset =
        Offset(rtl ? size.width - title.size.width : 0, 0);
    final x = rtl ? _end : size.width - _end - trailing.size.width;
    final y = size.height - _bottom - trailing.size.height;
    (trailing.parentData! as _Slot).offset = Offset(x, y);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  double computeMinIntrinsicHeight(double width) =>
      firstChild?.getMinIntrinsicHeight(width) ?? 0;
  @override
  double computeMaxIntrinsicHeight(double width) =>
      firstChild?.getMaxIntrinsicHeight(width) ?? 0;
}
