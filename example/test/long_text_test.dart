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
    TrPagination controls() =>
        tester.widget<TrPagination>(find.byType(TrPagination));
    final pager = tester
        .widget<TrLongTextPager>(find.byType(TrLongTextPager))
        .controller;
    final view = tester.widget<PageView>(find.byType(PageView)).controller!;

    expect(controls().pageCount, greaterThan(1));
    final endBeforePadding = pager.pages.first.end;
    final paddingSlider = tester
        .widgetList<TrSlider>(find.byType(TrSlider))
        .elementAt(1);
    paddingSlider.onChanged!(32);
    await tester.pumpAndSettle();
    expect(pager.pages.first.end, lessThan(endBeforePadding));
    expect(controls().pageCount, pager.pageCount);
    paddingSlider.onChanged!(12);
    await tester.pumpAndSettle();
    expect(pager.pages.first.end, endBeforePadding);
    await tester.tap(find.byTooltip('下一页'));
    await tester.pumpAndSettle();
    expect(controls().page, 2);
    expect(pager.page, 2);
    expect(view.page, 1);
    expect(find.text('下方描述行 · 第 2 页'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(280, 0));
    await tester.pumpAndSettle();
    expect(controls().page, 1);
    expect(pager.page, 1);
    expect(view.page, 0);
    pager.jumpToPage(pager.pageCount);
    await tester.pumpAndSettle();
    expect(view.page, pager.pageCount - 1);
    expect(controls().page, pager.pageCount);
    final oldPageCount = controls().pageCount;
    tester.widget<TrSlider>(find.byType(TrSlider).first).onChanged!(420);
    await tester.pumpAndSettle();
    expect(controls().pageCount, lessThanOrEqualTo(oldPageCount));
    expect(view.page, 0);
    final input = find.descendant(
      of: find.byType(TrLongTextField),
      matching: find.byType(TextField),
    );
    await tester.enterText(input, '新分页正文');
    await tester.pumpAndSettle();
    expect(controls().pageCount, 1);
    expect(tester.widget<TrLongText>(find.byType(TrLongText)).text, '新分页正文');
    expect(find.text('下方描述行 · 第 1 页'), findsOneWidget);
    await tester.enterText(input, '');
    await tester.pumpAndSettle();
    expect(pager.isReady, isFalse);
    expect(find.byType(TrPagination), findsNothing);
    expect(find.text('暂无正文'), findsOneWidget);
    await tester.enterText(input, '恢复阅读');
    await tester.pumpAndSettle();
    expect(controls().page, 1);
    expect(view.page, 0);
    expect(tester.takeException(), isNull);
  });
}
