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
    final controller = TrLongTextPagerController();
    addTearDown(controller.dispose);
    var changed = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 252,
            height: 170,
            child: Column(
              children: [
                Expanded(
                  child: TrLongTextPager(
                    text: List.filled(12, '正文内容用于测试实际分页和可用的阅读高度。').join(),
                    fontSize: 15,
                    lineHeight: 1.4,
                    controller: controller,
                    onPageChanged: (page) => changed = page,
                  ),
                ),
                AnimatedBuilder(
                  animation: controller,
                  builder: (context, _) {
                    final pageCount = controller.pageCount;
                    final visiblePageCount = pageCount == 0 ? 1 : pageCount;
                    return TrPagination(
                      page: controller.page.clamp(1, visiblePageCount),
                      pageCount: visiblePageCount,
                      onChanged: controller.jumpToPage,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.pageCount, greaterThan(1));
    expect(controller.page, 1);
    expect(
      find.descendant(
        of: find.byType(TrLongTextPager),
        matching: find.byType(TrPagination),
      ),
      findsNothing,
    );
    final bodyHeight = tester.getSize(find.byType(TrLongText)).height;
    final availableHeight = tester.getSize(find.byType(TrLongTextPager)).height;
    expect(bodyHeight, availableHeight);
    await tester.tap(find.byTooltip('下一页'));
    await tester.pumpAndSettle();
    expect(controller.page, 2);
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
                pagerBuilder: (context, page, pageCount, _, pageBuilder) =>
                    Stack(
                      children: [
                        pageBuilder(context, page),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Text('$page / $pageCount'),
                        ),
                      ],
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.hasClients, isTrue);
      expect(controller.page, 2);
      expect(controller.hasPreviousPage, isTrue);
      expect(controller.pageCount, greaterThan(1));
      expect(find.text('2 / ${controller.pageCount}'), findsOneWidget);

      controller.jumpToPage(1);
      await tester.pumpAndSettle();
      expect(controller.page, 1);
      expect(controller.hasPreviousPage, isFalse);
      expect(controller.hasNextPage, isTrue);
      controller.previousPage();
      controller.jumpToPage(1);
      expect(changed, [1]);

      controller.jumpToPage(controller.pageCount);
      await tester.pumpAndSettle();
      expect(controller.page, controller.pageCount);
      expect(controller.hasNextPage, isFalse);

      controller.previousPage();
      await tester.pumpAndSettle();
      expect(controller.page, controller.pageCount - 1);

      controller.jumpToPage(controller.pageCount + 10);
      await tester.pumpAndSettle();
      expect(controller.page, controller.pageCount);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Read-only page ranges match the original text and rendered pages',
    (tester) async {
      final controller = TrLongTextPagerController();
      addTearDown(controller.dispose);
      expect(controller.isReady, isFalse);
      expect(controller.currentPage, isNull);
      expect(controller.pages, isEmpty);
      final source = '${List.filled(20, '测试👨‍👩‍👧‍👦和换行。').join()}\r\n第二段。';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 240,
              height: 100,
              child: TrLongTextPager(text: source, controller: controller),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final pages = controller.pages;
      expect(controller.isReady, isTrue);
      expect(pages, hasLength(greaterThan(1)));
      expect(pages.clear, throwsUnsupportedError);
      expect(pages.first.continuesParagraph, isFalse);
      expect(pages[1].continuesParagraph, isTrue);
      var start = 0;
      for (final (index, range) in pages.indexed) {
        expect(range.start, start);
        expect(range.end, greaterThan(start));
        expect(
          source.substring(0, range.end).characters.length +
              source.substring(range.end).characters.length,
          source.characters.length,
        );
        controller.jumpToPage(index + 1);
        await tester.pumpAndSettle();
        expect(controller.pages, same(pages));
        expect(controller.currentPage, same(range));
        final text = tester
            .widgetList<TrText>(find.byType(TrText))
            .map((paragraph) => paragraph.text)
            .join();
        expect(text, source.substring(start, range.end).replaceAll('\r\n', ''));
        start = range.end;
      }
      expect(start, source.length);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'A controller receives updated ranges even at the same page count',
    (tester) async {
      final first = TrLongTextPagerController();
      final second = TrLongTextPagerController(initialPage: 99);
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      final changes = <int>[];
      final ends = <int?>[];
      first.addListener(() => ends.add(first.currentPage?.end));

      Future<void> show(
        TrLongTextPagerController controller,
        String text, {
        double height = 60,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 200,
                height: height,
                child: TrLongTextPager(
                  text: text,
                  controller: controller,
                  onPageChanged: changes.add,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await show(first, '短文');
      await show(first, '另一段短文');
      expect(ends, [2, 5]);
      expect(changes, isEmpty);
      await show(second, '另一段短文');
      expect(first.hasClients, isFalse);
      expect(first.pages, isEmpty);
      expect(second.hasClients, isTrue);
      expect(second.page, 1);
      expect(second.currentPage?.end, 5);
      expect(changes, [1]);
      await show(second, '另一段短文', height: 1);
      expect(second.isReady, isFalse);
      expect(second.pageCount, 0);
      expect(second.currentPage, isNull);
      await show(second, '恢复');
      expect(second.isReady, isTrue);
      await show(second, '');
      expect(second.pages, isEmpty);
      expect(find.text('暂无正文'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('A continuation page does not restart paragraph indentation', (
    tester,
  ) async {
    final controller = TrLongTextPagerController();
    addTearDown(controller.dispose);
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
              controller: controller,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    controller.nextPage();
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
    final controller = TrLongTextPagerController();
    addTearDown(controller.dispose);
    final source =
        '${List.filled(5, '第一段的内容需要足够长，这样分页以后第一行是未结束段落的续文，下一段应该继续首行缩进。').join()}\n'
        '下一段。';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 172,
            height: 88,
            child: TrLongTextPager(
              text: source,
              fontSize: 14,
              lineHeight: 1,
              indentEm: 2,
              controller: controller,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.pageCount, greaterThan(1));
    controller.nextPage();
    await tester.pumpAndSettle();
    final paragraphs = tester.widgetList<TrText>(
      find.descendant(
        of: find.byType(TrLongTextPager),
        matching: find.byType(TrText),
      ),
    );
    expect(paragraphs.first.firstLineIndentEm, isNull);
    while (controller.page < controller.pageCount) {
      controller.nextPage();
      await tester.pumpAndSettle();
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
    final controller = TrLongTextPagerController();
    addTearDown(controller.dispose);
    final changed = <int>[];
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
                    controller: controller,
                    onPageChanged: changed.add,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final narrowCount = controller.pageCount;
    controller.jumpToPage(narrowCount);
    await tester.pumpAndSettle();
    await tester.tap(find.text('扩大阅读区域'));
    await tester.pumpAndSettle();
    final wideCount = controller.pageCount;
    expect(wideCount, lessThan(narrowCount));
    expect(controller.page, wideCount);
    expect(changed, [narrowCount, wideCount]);
    expect(controller.currentPage, same(controller.pages.last));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'A custom PageView builds pages by index and updates the controller',
    (tester) async {
      final controller = TrLongTextPagerController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 260,
              height: 180,
              child: TrLongTextPager(
                text: List.filled(10, '自定义分页栏依然复用分页长文本内部的排版切点。').join(),
                controller: controller,
                pagerBuilder: (context, page, count, pager, pageBuilder) =>
                    PageView.builder(
                      itemCount: count,
                      onPageChanged: (index) => pager.jumpToPage(index + 1),
                      itemBuilder: (context, index) =>
                          pageBuilder(context, index + 1),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TrPagination), findsNothing);
      expect(find.byType(PageView), findsOneWidget);
      expect(controller.pageCount, greaterThan(1));
      expect(controller.page, 1);
      await tester.drag(find.byType(PageView), const Offset(-240, 0));
      await tester.pumpAndSettle();
      expect(controller.page, 2);
      expect(controller.currentPage, same(controller.pages[1]));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'PageView measures each padded body after its header and footer',
    (tester) async {
      final pager = TrLongTextPagerController();
      final reference = TrLongTextPagerController();
      final view = PageController();
      addTearDown(pager.dispose);
      addTearDown(reference.dispose);
      addTearDown(view.dispose);
      final source = List.filled(5, '前后段落与跨页续文都应该在正文区域内完整显示。').join('\n');

      Widget reader(
        TrLongTextPagerController controller, {
        TrLongTextPagerBuilder? builder,
      }) => TrLongTextPager(
        text: source,
        controller: controller,
        fontSize: 14,
        lineHeight: 1.4,
        paragraphSpacing: 8,
        pagerBuilder: builder,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: 300,
                  height: 200,
                  child: reader(
                    pager,
                    builder: (context, page, count, controller, buildPage) =>
                        PageView.builder(
                          controller: view,
                          itemCount: count,
                          onPageChanged: (index) =>
                              controller.jumpToPage(index + 1),
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.fromLTRB(20, 8, 40, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 28),
                                Expanded(child: buildPage(context, index + 1)),
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),
                  ),
                ),
                SizedBox(width: 240, height: 120, child: reader(reference)),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(pager.pageCount, greaterThan(1));
      expect(
        pager.pages.map((p) => (p.start, p.end, p.continuesParagraph)),
        reference.pages.map((p) => (p.start, p.end, p.continuesParagraph)),
      );
      final measured = pager.pages;
      final topLeft =
          tester.getTopLeft(find.byType(PageView)) + const Offset(20, 36);
      for (var index = 0; index < pager.pageCount; index++) {
        view.jumpToPage(index);
        await tester.pumpAndSettle();
        expect(pager.page, index + 1);
        expect(pager.pages, same(measured));
        final paragraphs = find.descendant(
          of: find.byType(PageView),
          matching: find.byType(TrText),
        );
        expect(tester.getTopLeft(paragraphs.first), topLeft);
        expect(
          tester.getBottomRight(paragraphs.last).dy,
          lessThanOrEqualTo(topLeft.dy + 120),
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('An adjacent page cannot override the active body layout', (
    tester,
  ) async {
    final controller = TrLongTextPagerController();
    addTearDown(controller.dispose);
    var updates = 0;
    controller.addListener(() => updates++);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 480,
            height: 150,
            child: TrLongTextPager(
              text: List.filled(24, '邻页在翻页期间也可能同时布局。').join(),
              controller: controller,
              pagerBuilder: (context, page, count, pager, buildPage) => Row(
                children: [
                  SizedBox(width: 240, child: buildPage(context, page)),
                  if (page < count)
                    SizedBox(width: 180, child: buildPage(context, page + 1)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.pageCount, greaterThan(1));
    expect(updates, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Changing only the inner padding reflows content and restores zero-sized pages',
    (tester) async {
      final controller = TrLongTextPagerController(initialPage: 2);
      final inset = ValueNotifier<double>(0);
      addTearDown(controller.dispose);
      addTearDown(inset.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 280,
              height: 160,
              child: TrLongTextPager(
                text: List.filled(20, '改变页内留白，正文宽度和高度都应该重新测量。').join(),
                controller: controller,
                pagerBuilder: (context, page, count, pager, buildPage) =>
                    ValueListenableBuilder<double>(
                      valueListenable: inset,
                      builder: (context, value, child) =>
                          Padding(padding: EdgeInsets.all(value), child: child),
                      child: buildPage(context, page),
                    ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.page, 2);
      final oldCount = controller.pageCount;
      final oldEnd = controller.pages.first.end;
      inset.value = 32;
      await tester.pumpAndSettle();
      expect(controller.pageCount, greaterThan(oldCount));
      expect(controller.pages.first.end, lessThan(oldEnd));
      controller.jumpToPage(controller.pageCount);
      await tester.pumpAndSettle();
      inset.value = 0;
      await tester.pumpAndSettle();
      expect(controller.page, oldCount);
      expect(controller.pageCount, oldCount);
      inset.value = 80;
      await tester.pumpAndSettle();
      expect(controller.isReady, isFalse);
      expect(controller.pages, isEmpty);
      inset.value = 0;
      await tester.pumpAndSettle();
      expect(controller.pageCount, oldCount);
      expect(controller.pages.first.end, oldEnd);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Pager handles empty text and a region too small for one line', (
    tester,
  ) async {
    final controller = TrLongTextPagerController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 100,
            height: 55,
            child: TrLongTextPager(
              text: '正文',
              fontSize: 40,
              controller: controller,
            ),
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
            child: TrLongTextPager(text: '', controller: controller),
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
    final controller = TrLongTextPagerController();
    addTearDown(controller.dispose);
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
                controller: controller,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.pageCount, greaterThan(1));
    expect(tester.takeException(), isNull);
  });
}
