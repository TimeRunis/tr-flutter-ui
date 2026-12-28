import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

void main() {
  testWidgets('TrLongText only provides text formatting and paragraph layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: const TrAdaptiveScope(
            textScale: 1,
            spacingScale: 1,
            child: TrLongText(
              '  第一段   文本\n\n  第二段',
              fontSize: 20,
              lineHeight: 1.7,
              paragraphSpacing: 18,
              indentText: '›',
            ),
          ),
        ),
      ),
    );
    final paragraphs = tester.widgetList<TrText>(find.byType(TrText)).toList();
    expect(paragraphs, hasLength(2));
    expect(paragraphs.first.text, '第一段   文本');
    expect(paragraphs.first.firstLineIndentEm, 2);
    expect(paragraphs.last.firstLineIndentText, '›');
    expect(
      tester.getSize(find.byKey(const ValueKey('tr-long-text-gap-1'))).height,
      18,
    );
    final styled = tester
        .widgetList<RichText>(find.byType(RichText))
        .firstWhere((text) => text.text.toPlainText().contains('第一段'));
    expect((styled.text as TextSpan).style?.fontSize, 20);
    expect((styled.text as TextSpan).style?.height, 1.7);
  });

  testWidgets('Pager measures its real body constraints and navigates', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(300, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var changed = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 252,
            height: 170,
            child: TrLongTextPager(
              text: List.filled(12, '正文内容用于测试实际分页和可用的阅读高度。').join(),
              fontSize: 15,
              lineHeight: 1.4,
              onPageChanged: (page) => changed = page,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    var pager = tester.widget<TrPagination>(find.byType(TrPagination));
    expect(pager.pageCount, greaterThan(1));
    expect(pager.page, 1);
    final bodyHeight = tester.getSize(find.byType(TrLongText)).height;
    final availableHeight = tester.getSize(find.byType(TrLongTextPager)).height;
    expect(bodyHeight, lessThan(availableHeight));
    await tester.tap(find.byTooltip('下一页'));
    await tester.pumpAndSettle();
    pager = tester.widget<TrPagination>(find.byType(TrPagination));
    expect(pager.page, 2);
    expect(changed, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Pager controller exposes page state and drives custom controls',
    (tester) async {
      final controller = TrLongTextPagerController(initialPage: 2);
      addTearDown(controller.dispose);
      final changed = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: trTheme(),
          home: Scaffold(
            body: SizedBox(
              width: 252,
              height: 170,
              child: TrLongTextPager(
                text: List.filled(12, '正文内容用于测试控制器对页码的读写。').join(),
                fontSize: 15,
                controller: controller,
                onPageChanged: changed.add,
                paginationBuilder: (context, page, pageCount, _) =>
                    Text('$page / $pageCount'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.hasClients, isTrue);
      expect(controller.page, 2);
      expect(controller.pageCount, greaterThan(1));
      expect(find.text('2 / ${controller.pageCount}'), findsOneWidget);

      controller.jumpToPage(controller.pageCount);
      await tester.pumpAndSettle();
      expect(controller.page, controller.pageCount);
      expect(changed.last, controller.pageCount);

      controller.previousPage();
      await tester.pumpAndSettle();
      expect(controller.page, controller.pageCount - 1);

      controller.jumpToPage(controller.pageCount + 10);
      await tester.pumpAndSettle();
      expect(controller.page, controller.pageCount);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('A continuation page does not restart paragraph indentation', (
    tester,
  ) async {
    final source = List.filled(
      8,
      '这是一个长度很长的连续段落，用于确认分页后不会把新的正文再次当成段落首行添加缩进。',
    ).join();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 110,
            child: TrLongTextPager(
              text: source,
              fontSize: 14,
              lineHeight: 1,
              indentEm: 2,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('下一页'));
    await tester.pumpAndSettle();
    final paragraphs = tester.widgetList<TrText>(
      find.descendant(
        of: find.byType(TrLongTextPager),
        matching: find.byType(TrText),
      ),
    );
    expect(paragraphs, isNotEmpty);
    expect(paragraphs.first.firstLineIndentEm, isNull);
  });

  testWidgets('A continuation and its following paragraph keep their indents', (
    tester,
  ) async {
    const source =
        '第一段的内容需要足够长，这样分页以后第一行是未结束段落的续文，下一段应该继续首行缩进。\n'
        '下一段。';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 172,
            height: 144,
            child: const TrLongTextPager(
              text: source,
              fontSize: 14,
              lineHeight: 1,
              indentEm: 2,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final pager = tester.widget<TrPagination>(find.byType(TrPagination));
    expect(pager.pageCount, greaterThan(1));
    await tester.tap(find.byTooltip('下一页'));
    await tester.pumpAndSettle();
    final paragraphs = tester.widgetList<TrText>(
      find.descendant(
        of: find.byType(TrLongTextPager),
        matching: find.byType(TrText),
      ),
    );
    final continuation = paragraphs.firstWhere(
      (paragraph) => paragraph.text.startsWith('未结束段落的续文'),
    );
    expect(continuation.firstLineIndentEm, isNull);
    var current = pager.page;
    while (current < pager.pageCount) {
      await tester.tap(find.byTooltip('下一页'));
      await tester.pumpAndSettle();
      current++;
    }
    final finalParagraph = tester
        .widgetList<TrText>(
          find.descendant(
            of: find.byType(TrLongTextPager),
            matching: find.byType(TrText),
          ),
        )
        .firstWhere((paragraph) => paragraph.text == '下一段。');
    expect(finalParagraph.firstLineIndentEm, 2);
  });

  testWidgets('A resized reader recalculates the available pages', (
    tester,
  ) async {
    var size = const Size(220, 120);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, update) => Column(
              children: [
                TextButton(
                  onPressed: () => update(() => size = const Size(300, 240)),
                  child: const Text('扩大阅读区域'),
                ),
                SizedBox(
                  width: size.width,
                  height: size.height,
                  child: TrLongTextPager(
                    text: List.filled(18, '尺寸改变会重新计算页码与每页正文。').join(),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final narrowCount = tester
        .widget<TrPagination>(find.byType(TrPagination))
        .pageCount;
    await tester.tap(find.text('扩大阅读区域'));
    await tester.pumpAndSettle();
    final wideCount = tester
        .widget<TrPagination>(find.byType(TrPagination))
        .pageCount;
    expect(wideCount, lessThan(narrowCount));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Custom pagination controls can replace TrPagination', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 260,
            height: 180,
            child: TrLongTextPager(
              text: List.filled(10, '自定义分页栏依然复用分页长文本内部的排版切点。').join(),
              paginationBuilder: (context, page, count, onChanged) => Row(
                children: [
                  TextButton(
                    onPressed: page < count ? () => onChanged(page + 1) : null,
                    child: Text('$page / $count'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TrPagination), findsNothing);
    final firstPage = find.byWidgetPredicate(
      (widget) =>
          widget is Text && RegExp(r'^1 / \d+$').hasMatch(widget.data ?? ''),
    );
    expect(firstPage, findsOneWidget);
    await tester.tap(firstPage);
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text && RegExp(r'^2 / \d+$').hasMatch(widget.data ?? ''),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Pager handles empty text and a region too small for one line', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            height: 55,
            child: const TrLongTextPager(text: '正文', fontSize: 40),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('空间不足，请增加阅读区域或减小字号'), findsOneWidget);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 220,
            height: 100,
            child: const TrLongTextPager(text: ''),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('暂无正文'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pager honors accessibility and responsive text scaling', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(1.5),
              boldText: true,
              lineHeightScaleFactorOverride: 1.8,
            ),
            child: SizedBox(
              width: 230,
              height: 190,
              child: TrLongTextPager(
                text: List.filled(10, '字体缩放会影响排版和分页容量。').join(),
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<TrPagination>(find.byType(TrPagination)).pageCount,
      greaterThan(1),
    );
    expect(tester.takeException(), isNull);
  });
}
