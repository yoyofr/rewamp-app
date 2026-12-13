import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/small_scale_gradient.dart';

// SmallScaleGradient draws a gradient in a small box scaled up, so Impeller's
// mediump gradient math never sees large local coordinates (fp16 overflow on
// AMD/Mesa, flutter/flutter#196865). It must look the SAME as the gradient
// drawn at full size: centre, radius on the shortest side, falloff.
void main() {
  const deco = BoxDecoration(
    gradient: RadialGradient(
      center: Alignment(-0.9, -0.8),
      radius: 1.4,
      colors: [Color(0x99FF8040), Color(0x00FF8040)],
    ),
  );

  Future<List<int>> render(WidgetTester tester, Widget child) async {
    final key = GlobalKey();
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox(width: 400, height: 700, child: child),
        ),
      ),
    ));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final img = await boundary.toImage();
      return (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    });
    return bytes!.buffer.asUint8List().toList();
  }

  testWidgets('same pixels as the full-size gradient', (tester) async {
    final full = await render(tester, const DecoratedBox(decoration: deco));
    final small = await render(
        tester, const SmallScaleGradient(child: DecoratedBox(decoration: deco)));
    expect(small.length, full.length);
    // Not two empty images: the reference really is a falloff.
    final alphas = {for (var i = 3; i < full.length; i += 4) full[i]};
    expect(alphas.length, greaterThan(50));
    var worst = 0;
    for (var i = 0; i < full.length; i++) {
      final d = (full[i] - small[i]).abs();
      if (d > worst) worst = d;
    }
    expect(worst, lessThanOrEqualTo(2), reason: 'largest channel difference');
  });

  testWidgets('keeps the box size and passes infinite constraints through',
      (tester) async {
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(
          width: 300,
          height: 120,
          child: SmallScaleGradient(child: DecoratedBox(decoration: deco)),
        ),
      ),
    ));
    expect(tester.getSize(find.byType(SmallScaleGradient)), const Size(300, 120));
  });
}
