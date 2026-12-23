import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

void main() {
  test('responsive scales stay within the documented width range', () {
    final narrow = TrAdaptiveScale.forWidth(360);
    final reference = TrAdaptiveScale.forWidth(1280);
    final wide = TrAdaptiveScale.forWidth(1920);

    expect(narrow.component, .82);
    expect(narrow.spacing, .8);
    expect(narrow.text, .94);
    expect(reference.component, 1);
    expect(reference.spacing, 1);
    expect(reference.text, 1);
    expect(wide.component, 1.12);
    expect(wide.spacing, 1.1);
    expect(wide.text, 1.05);
    expect(narrow.touchTarget(44), 44);
  });

  testWidgets('text and icons adapt to the logical view width', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              TrText('自适应文字', style: TextStyle(fontSize: 20)),
              TrIcon(LucideIcons.star, size: 18),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('自适应文字')).style!.fontSize,
      closeTo(18.8, .001),
    );
    expect(tester.widget<Icon>(find.byType(Icon)).size, closeTo(14.76, .001));

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pump();
    expect(
      tester.widget<Text>(find.text('自适应文字')).style!.fontSize,
      closeTo(20, .001),
    );
    expect(tester.widget<Icon>(find.byType(Icon)).size, closeTo(18, .001));
  });

  testWidgets('a local scope can set fixed category scales', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TrAdaptiveScope(
            componentScale: 1.2,
            spacingScale: 1,
            textScale: 1.1,
            child: Column(
              children: [
                TrText('自定义文字', style: TextStyle(fontSize: 20)),
                TrIcon(LucideIcons.star, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('自定义文字')).style!.fontSize,
      closeTo(22, .001),
    );
    expect(tester.widget<Icon>(find.byType(Icon)).size, closeTo(21.6, .001));
  });
}
