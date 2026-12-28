import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';
import 'package:tr_ui_docs/catalog.dart';

void main() {
  testWidgets('Long text demo previews editable paragraph styles', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(340, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SingleChildScrollView(child: catalog['long_text']!.demo),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TrLongText), findsOneWidget);
    expect(find.byType(TrLongTextPager), findsNothing);
    final input = find.descendant(
      of: find.byType(TrLongTextField),
      matching: find.byType(TextField),
    );
    await tester.enterText(input, '新的段落\n第二个段落');
    await tester.pumpAndSettle();
    expect(
      tester.widget<TrLongText>(find.byType(TrLongText)).text,
      '新的段落\n第二个段落',
    );
    expect(find.byKey(const ValueKey('tr-long-text-gap-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Long text pager demo adjusts and changes reader pages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SingleChildScrollView(child: catalog['long_text_pager']!.demo),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TrLongTextPager), findsOneWidget);
    int pageCount() => int.parse(
      tester
          .widget<TrText>(find.byKey(const ValueKey('long-text-pager-count')))
          .text
          .split('/')
          .last
          .trim(),
    );

    expect(pageCount(), greaterThan(1));
    await tester.tap(find.byTooltip('下一页'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TrText>(find.byKey(const ValueKey('long-text-pager-count')))
          .text,
      startsWith('2 / '),
    );
    expect(find.text('下方描述行 · 第 2 页'), findsOneWidget);
    final oldPageCount = pageCount();
    final controls = tester.widgetList<TrSlider>(find.byType(TrSlider));
    controls.first.onChanged!(420);
    await tester.pumpAndSettle();
    expect(pageCount(), lessThanOrEqualTo(oldPageCount));
    final input = find.descendant(
      of: find.byType(TrLongTextField),
      matching: find.byType(TextField),
    );
    await tester.enterText(input, '新分页正文');
    await tester.pumpAndSettle();
    expect(find.text('下方描述行 · 第 1 页'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
