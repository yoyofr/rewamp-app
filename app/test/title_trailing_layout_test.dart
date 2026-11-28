import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rewamp/title_trailing_layout.dart';

void main() {
  Future<double> roomFor(WidgetTester t, double width, double titleW,
      {TextDirection dir = TextDirection.ltr}) async {
    late double room;
    await t.pumpWidget(Directionality(
      textDirection: dir,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: TitleTrailingLayout(
            title: SizedBox(width: titleW, height: 40),
            trailing: LayoutBuilder(builder: (_, box) {
              room = box.maxWidth;
              return const SizedBox(width: 20, height: 20);
            }),
          ),
        ),
      ),
    ));
    return room;
  }

  testWidgets('les pastilles reçoivent la place que le titre laisse', (t) async {
    // 400 − 150 (titre) − 8 (écart) − 12 (retrait de fin)
    expect(await roomFor(t, 400, 150), 230);
    expect(await roomFor(t, 400, 390), 0);
  });

  testWidgets('hauteur = celle du titre, pastille calée en bas côté fin', (t) async {
    await roomFor(t, 400, 150);
    final box = t.renderObject<RenderBox>(find.byType(TitleTrailingLayout));
    expect(box.size, const Size(400, 40));
    final pill = t.getTopLeft(find.byType(LayoutBuilder));
    expect(pill, const Offset(400 - 12 - 20, 40 - 2 - 20));
  });

  testWidgets('RTL: la pastille passe à gauche', (t) async {
    await roomFor(t, 400, 150, dir: TextDirection.rtl);
    expect(t.getTopLeft(find.byType(LayoutBuilder)).dx, 12);
  });
}
