import 'package:flutter/gestures.dart' show HitTestResult, PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderObject, RendererBinding;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

Widget app(Widget body, {bool dark = false}) => MaterialApp(
  theme: TrPalette(dark).theme,
  home: Scaffold(
    body: Center(child: SizedBox(width: 320, child: body)),
  ),
);

void main() {
  test('TrPalette and contrast follow the client defaults', () {
    const light = TrPalette(false), dark = TrPalette(true);
    expect(light.canvas, Colors.white);
    expect(light.panel, const Color(0xfff7f7f7));
    expect(dark.panel, const Color(0xff141414));
    expect(dark.canvas, const Color(0xff1b1b1b));
    for (final canvas in [light.canvas, dark.canvas, const Color(0xff6a6a6a)]) {
      final accent = readableAccent(canvas, canvas);
      final ratio =
          (canvas.computeLuminance() + .05) / (accent.computeLuminance() + .05);
      expect(ratio >= 4.5 || ratio <= 1 / 4.5, isTrue);
    }
  });
  test('Readable ink chooses the higher WCAG contrast foreground', () {
    expect(readableOn(const Color(0xff1478e8)), Colors.white);
    expect(readableOn(const Color(0xffe53935)), Colors.white);
    expect(readableOn(const Color(0xff3b9cff)), const Color(0xff202020));
    expect(readableOn(const Color(0xffffde72)), const Color(0xff202020));
    expect(readableOn(const Color(0xff23735e)), Colors.white);
    expect(readableOn(const Color(0xff00b2ff)), const Color(0xff202020));
    expect(readableOn(const Color(0xff666666)), Colors.white);
    expect(readableOn(const Color(0xff8a8a8a)), const Color(0xff202020));
    for (final fill in [
      const Color(0xff1478e8),
      const Color(0xffe53935),
      const Color(0xff3b9cff),
      const Color(0xff23735e),
      const Color(0xff69d3a1),
      const Color(0xffffde72),
      Colors.black,
      Colors.white,
    ]) {
      final ink = readableOn(fill);
      final a = fill.computeLuminance();
      final b = ink.computeLuminance();
      final ratio = (a > b ? a + .05 : b + .05) / (a > b ? b + .05 : a + .05);
      expect(ratio, greaterThanOrEqualTo(4));
    }
  });

  testWidgets('Divider keeps horizontal inset around the line', (tester) async {
    await tester.pumpWidget(app(const TrDivider()));
    final inset = tester.widget<Padding>(
      find.ancestor(of: find.byType(Divider), matching: find.byType(Padding)),
    );
    expect(inset.padding, const EdgeInsets.symmetric(horizontal: 16));
    final verticalMargins = tester.widgetList<SizedBox>(
      find.descendant(
        of: find.byType(TrDivider),
        matching: find.byType(SizedBox),
      ),
    );
    expect(verticalMargins.map((margin) => margin.height), [16, 1, 16]);
    expect(tester.getSize(find.byType(Divider)).width, 288);
    expect(tester.getSize(find.byType(Divider)).height, 1);
  });

  testWidgets('TrBackToTop appears after threshold and scrolls to start', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: TrBackToTop(
            controller: controller,
            threshold: 120,
            child: TrFastScrollView(
              controller: controller,
              slivers: [
                SliverList.builder(
                  itemCount: 40,
                  itemBuilder: (_, index) =>
                      SizedBox(height: 64, child: Text('Row $index')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final interaction = find.byKey(
      const ValueKey('tr-back-to-top-interaction'),
    );
    expect(tester.widget<IgnorePointer>(interaction).ignoring, isTrue);

    controller.jumpTo(240);
    await tester.pump();
    expect(tester.widget<IgnorePointer>(interaction).ignoring, isFalse);
    await tester.pumpAndSettle();
    expect(find.byTooltip('回到顶部'), findsOneWidget);

    await tester.tap(find.byTooltip('回到顶部'));
    await tester.pumpAndSettle();
    expect(controller.offset, 0);
  });

  testWidgets('TrBackToTop accepts a custom action builder', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: TrBackToTop(
            controller: controller,
            threshold: 0,
            buttonBuilder: (context, onPressed) =>
                TrButton('顶部', icon: LucideIcons.arrowUp, onPressed: onPressed),
            child: ListView.builder(
              controller: controller,
              itemExtent: 64,
              itemCount: 40,
              itemBuilder: (_, index) => Text('Row $index'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    controller.jumpTo(160);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TrButton, '顶部'), findsOneWidget);
  });

  testWidgets('TrFastScrollView shares its controller with the scrollbar', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            height: 240,
            child: TrFastScrollView(
              controller: controller,
              slivers: [
                SliverList.builder(
                  itemCount: 40,
                  itemBuilder: (_, index) =>
                      SizedBox(height: 48, child: Text('Row $index')),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final scrollView = tester.widget<CustomScrollView>(
      find.descendant(
        of: find.byType(TrFastScrollView),
        matching: find.byType(CustomScrollView),
      ),
    );
    final scrollbar = tester.widget<RawScrollbar>(find.byType(RawScrollbar));
    expect(scrollView.controller, same(controller));
    expect(scrollbar.controller, same(controller));
    expect(controller.hasClients, isTrue);
    controller.jumpTo(160);
    await tester.pump();
    expect(controller.offset, 160);
  });

  testWidgets('TrListView can switch between lazy and eager item creation', (
    tester,
  ) async {
    var lazyBuilds = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 240,
            child: TrListView(
              itemCount: 100,
              itemExtent: 48,
              itemBuilder: (_, index) {
                lazyBuilds++;
                return Text('Lazy $index');
              },
            ),
          ),
        ),
      ),
    );
    expect(lazyBuilds, lessThan(100));

    var eagerBuilds = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 240,
            child: TrListView(
              itemCount: 100,
              itemExtent: 48,
              lazy: false,
              itemBuilder: (_, index) {
                eagerBuilds++;
                return Text('Eager $index');
              },
            ),
          ),
        ),
      ),
    );
    expect(eagerBuilds, 100);
  });

  testWidgets('Date picker landscape input header stays compact', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: TrDatePicker(
                value: DateTime(2027, 4, 12),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TrDatePicker));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Switch to input'));
    await tester.pumpAndSettle();

    final dateText = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    ).formatMediumDate(DateTime(2027, 4, 12));
    final header = tester
        .widgetList<Text>(find.text(dateText))
        .firstWhere((text) => text.style?.fontSize == 18);
    expect(header.style?.fontSize, 18);
  });

  testWidgets('Accordion header hover has square lower corners when open', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const TrAccordion(
          title: '详情',
          expanded: true,
          onChanged: null,
          child: Text('内容'),
        ),
      ),
    );
    final header = tester.widget<TrRow>(find.byType(TrRow).first);
    expect(
      header.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(16)),
    );
  });

  testWidgets('Date picker hover targets have inset backgrounds', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        TrDatePicker(
          value: DateTime(2027, 4, 12),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (_) {},
        ),
      ),
    );
    await tester.tap(find.byType(TrRow).first);
    await tester.pumpAndSettle();

    final dialog = find.byType(Dialog).first;
    final dialogTargets = tester
        .widgetList<InkResponse>(
          find.descendant(
            of: dialog,
            matching: find.byWidgetPredicate((widget) => widget is InkResponse),
          ),
        )
        .where((widget) => widget.onTap != null)
        .toList();
    final targetRects = <InkResponse, Rect>{};
    final renderRects = <RenderObject, Rect>{};
    for (final target in dialogTargets) {
      final finder = find.byWidget(target);
      final rect = tester.getRect(finder);
      targetRects[target] = rect;
      renderRects[tester.renderObject(finder)] = rect;
    }

    Offset? overlapPosition;
    Rect? expectedOverlapRect;
    var overlapTargetCount = 0;
    for (var first = 0; first < dialogTargets.length; first++) {
      final firstRect = targetRects[dialogTargets[first]]!;
      for (var second = first + 1; second < dialogTargets.length; second++) {
        final intersection = firstRect.intersect(
          targetRects[dialogTargets[second]]!,
        );
        if (intersection.isEmpty) continue;
        for (final x in [.25, .5, .75]) {
          for (final y in [.25, .5, .75]) {
            final position = Offset(
              intersection.left + intersection.width * x,
              intersection.top + intersection.height * y,
            );
            final containing = dialogTargets
                .where((target) => targetRects[target]!.contains(position))
                .toList();
            if (containing.length < 2) continue;

            final hitTest = HitTestResult();
            RendererBinding.instance.hitTestInView(
              hitTest,
              position,
              tester.view.viewId,
            );
            Rect? hitRect;
            for (final entry in hitTest.path) {
              final renderObject = entry.target;
              if (renderObject is RenderObject) {
                hitRect = renderRects[renderObject];
                if (hitRect != null) break;
              }
            }
            if (hitRect == null) continue;

            overlapPosition = position;
            expectedOverlapRect = hitRect;
            overlapTargetCount = containing.length;
            break;
          }
          if (overlapPosition != null) break;
        }
        if (overlapPosition != null) break;
      }
    }
    expect(overlapPosition, isNotNull);
    expect(overlapTargetCount, greaterThan(1));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(overlapPosition!);
    await tester.pump();
    final hover = find.byKey(const ValueKey('tr-date-picker-hover-inset'));
    expect(hover, findsOneWidget);
    expect(tester.getRect(hover), expectedOverlapRect!.deflate(4));

    final monthToggle = find
        .descendant(
          of: find.byType(CalendarDatePicker),
          matching: find.byType(InkWell),
        )
        .first;
    await mouse.moveTo(tester.getCenter(monthToggle));
    await tester.pump();
    expect(hover, findsOneWidget);
    expect(
      tester.getRect(hover).width,
      lessThan(tester.getRect(monthToggle).width),
    );
    expect(
      tester.getRect(hover).height,
      lessThan(tester.getRect(monthToggle).height),
    );
    expect(
      tester.getRect(hover).center.dx,
      closeTo(tester.getRect(monthToggle).center.dx, 1),
    );
    expect(
      tester.getRect(hover).center.dy,
      closeTo(tester.getRect(monthToggle).center.dy, 1),
    );

    final day = find.text('15');
    await mouse.moveTo(tester.getCenter(day));
    await tester.pump();
    final dayInk = tester.widget<InkResponse>(
      find.ancestor(of: day, matching: find.byType(InkResponse)).first,
    );
    expect(
      dayInk.overlayColor?.resolve({WidgetState.hovered}),
      Colors.transparent,
    );
    expect(hover, findsOneWidget);
    expect(
      tester.getRect(hover).width,
      lessThan(
        tester
            .getRect(
              find.ancestor(of: day, matching: find.byType(InkResponse)).first,
            )
            .width,
      ),
    );
    await mouse.removePointer();
  });

  testWidgets('Floating filter keeps hover color inside the tab margin', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          height: 300,
          child: TrFloatingFilters(
            const [
              TrFilterTab('全部', LucideIcons.layers),
              TrFilterTab('收藏', LucideIcons.star),
            ],
            0,
            (_) {},
            glass: false,
            pageBuilder: (_, index) => Center(child: Text('页面 $index')),
          ),
        ),
      ),
    );
    final secondTab = find.byKey(const ValueKey('floating-tab-1'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(secondTab));
    await tester.pump();
    final hover = find.byKey(const ValueKey('floating-hover-background'));
    expect(hover, findsOneWidget);
    expect(
      tester.getRect(hover).width,
      lessThan(tester.getRect(secondTab).width),
    );
    expect(
      tester.getRect(hover).height,
      lessThan(tester.getRect(secondTab).height),
    );
    await mouse.removePointer();
  });

  testWidgets('Floating filter tabs have a visible gap', (tester) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          height: 300,
          child: TrFloatingFilters(
            const [
              TrFilterTab('全部', LucideIcons.layers),
              TrFilterTab('收藏', LucideIcons.star),
            ],
            0,
            (_) {},
            glass: false,
            pageBuilder: (_, index) => Center(child: Text('页面 $index')),
          ),
        ),
      ),
    );
    final first = tester.getRect(find.byKey(const ValueKey('floating-tab-0')));
    final second = tester.getRect(find.byKey(const ValueKey('floating-tab-1')));
    expect(second.left - first.right, 8);
  });

  testWidgets('Floating filter bar fills parent width minus its margin', (
    tester,
  ) async {
    Widget host(List<TrFilterTab> tabs) => MaterialApp(
      theme: trTheme(),
      home: Scaffold(
        body: SizedBox(
          width: 600,
          height: 300,
          child: TrFloatingFilters(
            tabs,
            0,
            (_) {},
            glass: false,
            pageBuilder: (_, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      host(const [
        TrFilterTab('A', LucideIcons.home),
        TrFilterTab('B', LucideIcons.settings),
      ]),
    );
    final shortWidth = tester
        .getSize(find.byKey(const ValueKey('floating-bar-surface')))
        .width;
    expect(shortWidth, 576);

    await tester.pumpWidget(
      host(const [
        TrFilterTab('所有项目和最近更新', LucideIcons.home),
        TrFilterTab('待处理的提醒', LucideIcons.settings),
      ]),
    );
    final longWidth = tester
        .getSize(find.byKey(const ValueKey('floating-bar-surface')))
        .width;
    expect(longWidth, shortWidth);

    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 300,
            child: TrFloatingFilters(
              const [TrFilterTab('A', LucideIcons.home)],
              0,
              (_) {},
              glass: false,
              pageBuilder: (_, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('floating-bar-surface'))).width,
      276,
    );
  });

  testWidgets('Floating filter margin can be customized', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 600,
            height: 300,
            child: TrFloatingFilters(
              const [TrFilterTab('A', LucideIcons.home)],
              0,
              (_) {},
              glass: false,
              margin: const EdgeInsets.fromLTRB(20, 8, 30, 16),
              pageBuilder: (_, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
    final bar = tester.widget<Container>(
      find.byKey(const ValueKey('floating-bar-container')),
    );
    expect(bar.margin, const EdgeInsets.fromLTRB(20, 8, 30, 16));
    expect(
      tester
          .widget<Padding>(
            find.byKey(const ValueKey('floating-content-padding')),
          )
          .padding,
      const EdgeInsets.all(7),
    );
    expect(
      tester
          .widget<Padding>(find.byKey(const ValueKey('floating-tab-padding-0')))
          .padding,
      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    );
  });

  testWidgets('Tabs and floating filters accept custom inner padding', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: Column(
            children: [
              TrTabs(
                const ['A', 'B'],
                0,
                (_) {},
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              SizedBox(
                height: 180,
                child: TrFloatingFilters(
                  const [TrFilterTab('A', LucideIcons.home)],
                  0,
                  (_) {},
                  glass: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  pageBuilder: (_, _) => const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      tester
          .widget<Container>(find.byKey(const ValueKey('tr-tabs-track')))
          .padding,
      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
    expect(
      tester
          .widget<Padding>(
            find.byKey(const ValueKey('floating-content-padding')),
          )
          .padding,
      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  });

  testWidgets('TrTabs label builder replaces the default text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: TrTabs(
            const ['全部', '待办'],
            1,
            (_) {},
            labelBuilder: (index, label, active) => Text(
              '$label ${active ? '选中' : '未选中'}',
              key: ValueKey('custom-tab-$index'),
            ),
          ),
        ),
      ),
    );
    expect(find.text('全部 未选中'), findsOneWidget);
    expect(find.text('待办 选中'), findsOneWidget);
    expect(find.byKey(const ValueKey('custom-tab-1')), findsOneWidget);
  });

  testWidgets('TrTabs tab padding can vary by content and available width', (
    tester,
  ) async {
    final widths = <int, double>{};
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: TrTabs(
              const ['短', '带徽标的长标签'],
              0,
              (_) {},
              tabPaddingBuilder: (_, index, label, selected, width) {
                widths[index] = width;
                final horizontal = (width / (label.length + 5))
                    .clamp(3.0, 14.0)
                    .toDouble();
                return EdgeInsets.symmetric(
                  horizontal: horizontal,
                  vertical: selected ? 3 : 2,
                );
              },
            ),
          ),
        ),
      ),
    );
    final buttons = tester.widgetList<TextButton>(
      find.descendant(
        of: find.byType(TrTabs),
        matching: find.byType(TextButton),
      ),
    );
    final first = buttons.first.style!.padding!.resolve({}) as EdgeInsets;
    final second = buttons.last.style!.padding!.resolve({}) as EdgeInsets;
    expect(widths.keys, containsAll([0, 1]));
    expect(widths[0], widths[1]);
    expect(first.left, greaterThan(second.left));
  });

  testWidgets('Custom primary fill keeps a legible foreground', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(primary: const Color(0xffffde72)),
        home: Scaffold(body: TrButton('保存', onPressed: () {})),
      ),
    );
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.style!.backgroundColor!.resolve({}), const Color(0xffffde72));
    expect(button.style!.foregroundColor!.resolve({}), const Color(0xff202020));
  });
  testWidgets('Blue primary buttons use the higher contrast text color', (
    tester,
  ) async {
    const blue = Color(0xff1478e8);
    final theme = trTheme(primary: blue);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TrButton('登录 pixiv', onPressed: () {}),
                FilledButton(onPressed: () {}, child: const Text('手动填写')),
              ],
            ),
          ),
        ),
      ),
    );
    final button = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('登录 pixiv'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(button.style!.backgroundColor!.resolve({}), blue);
    expect(button.style!.foregroundColor!.resolve({}), Colors.white);
    expect(
      theme.filledButtonTheme.style!.foregroundColor!.resolve({}),
      Colors.white,
    );
    for (final label in ['登录 pixiv', '手动填写']) {
      final richText = tester.widget<RichText>(
        find.descendant(of: find.text(label), matching: find.byType(RichText)),
      );
      expect(richText.text.style?.color, Colors.white);
    }
  });
  testWidgets('Custom foreground colors override automatic contrast', (
    tester,
  ) async {
    const themeColor = Color(0xff9ee6ff);
    const paramColor = Color(0xffffde72);
    final theme = trTheme(primary: const Color(0xff1478e8));
    final customTheme = theme.copyWith(
      filledButtonTheme: FilledButtonThemeData(
        style: theme.filledButtonTheme.style!.copyWith(
          foregroundColor: const WidgetStatePropertyAll(themeColor),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: customTheme,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TrButton(
                  '按钮自定义',
                  foregroundColor: paramColor,
                  onPressed: () {},
                ),
                TrButton('主题自定义', onPressed: () {}),
              ],
            ),
          ),
        ),
      ),
    );
    final customButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('按钮自定义'),
        matching: find.byType(FilledButton),
      ),
    );
    final themedButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('主题自定义'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(customButton.style!.foregroundColor!.resolve({}), paramColor);
    expect(themedButton.style!.foregroundColor!.resolve({}), themeColor);
  });
  testWidgets('Filled buttons follow the text theme font and fallback', (
    tester,
  ) async {
    final base = trTheme();
    final customTheme = base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: 'Microsoft YaHei',
        fontFamilyFallback: const ['Microsoft YaHei UI', 'PingFang SC'],
      ),
    );
    for (final theme in [
      base,
      trTheme(dark: true),
      trTheme(primary: const Color(0xff1f6feb)),
      customTheme,
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(onPressed: () {}, child: const Text('登录 pixiv')),
                  TrButton('手动填写 Session ID', onPressed: () {}),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final label = theme.textTheme.labelLarge!;
      for (final text in ['登录 pixiv', '手动填写 Session ID']) {
        final finder = find.text(text);
        final effective = tester
            .widget<DefaultTextStyle>(
              find
                  .ancestor(of: finder, matching: find.byType(DefaultTextStyle))
                  .first,
            )
            .style;
        expect(effective.fontFamily, label.fontFamily);
        expect(effective.fontFamilyFallback, label.fontFamilyFallback);
        expect(effective.fontSize, 15);
        expect(effective.fontWeight, FontWeight.w600);
      }
    }
  });
  testWidgets(
    'TrText picks contrasting ink from ancestor and explicit backgrounds',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: trTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const TrText('默认背景'),
                  const ColoredBox(
                    color: Color(0xff1478e8),
                    child: TrText('蓝色背景'),
                  ),
                  Container(
                    color: const Color(0xffffde72),
                    child: const TrText('黄色背景'),
                  ),
                  const Material(
                    color: Color(0xff23735e),
                    child: TrText('绿色背景'),
                  ),
                  Ink(
                    decoration: const BoxDecoration(color: Color(0xff1478e8)),
                    child: const TrText('Ink 背景'),
                  ),
                  const ColoredBox(
                    color: Color(0xff1478e8),
                    child: TrText('显式背景', background: Color(0xffffde72)),
                  ),
                  const TrText('无背景组件', background: Color(0xff23735e)),
                  const ColoredBox(
                    color: Color(0xff1478e8),
                    child: ColoredBox(
                      color: Color(0x80ffffff),
                      child: TrText('半透明叠层'),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(color: Color(0xff1478e8)),
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(color: Color(0xffffde72)),
                      child: TrText('前景装饰'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      const blue = Color(0xff1478e8);
      const yellow = Color(0xffffde72);
      const green = Color(0xff23735e);
      Color inkFor(String text) =>
          tester.widget<Text>(find.text(text)).style!.color!;
      expect(inkFor('默认背景'), const Color(0xff202020));
      expect(inkFor('蓝色背景'), Colors.white);
      expect(inkFor('黄色背景'), const Color(0xff202020));
      expect(inkFor('绿色背景'), Colors.white);
      expect(inkFor('Ink 背景'), Colors.white);
      expect(inkFor('显式背景'), readableOn(yellow));
      expect(inkFor('无背景组件'), readableOn(green));
      expect(
        inkFor('半透明叠层'),
        readableOn(Color.alphaBlend(const Color(0x80ffffff), blue)),
      );
      expect(inkFor('前景装饰'), Colors.white);
    },
  );
  testWidgets('TrText explicit color wins and keeps inherited typography', (
    tester,
  ) async {
    final theme = trTheme();
    final customTheme = theme.copyWith(
      textTheme: theme.textTheme.apply(
        fontFamily: 'Microsoft YaHei',
        fontFamilyFallback: const ['Microsoft YaHei UI'],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: customTheme,
        home: Scaffold(
          body: ColoredBox(
            color: const Color(0xff1478e8),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TrText('参数颜色', color: Color(0xff123456)),
                TrText(
                  '样式颜色',
                  style: TextStyle(color: Color(0xff654321), fontSize: 17),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final byColor = tester.widget<Text>(find.text('参数颜色'));
    expect(byColor.style!.color, const Color(0xff123456));
    final byStyle = tester.widget<Text>(find.text('样式颜色'));
    expect(byStyle.style!.color, const Color(0xff654321));
    expect(byStyle.style!.fontSize, 17);
    final richText = tester.widget<RichText>(
      find.descendant(of: find.text('参数颜色'), matching: find.byType(RichText)),
    );
    expect(richText.text.style?.fontFamily, 'Microsoft YaHei');
    expect(richText.text.style?.fontFamilyFallback, const [
      'Microsoft YaHei UI',
    ]);
  });
  testWidgets('TrText updates contrast when its background changes', (
    tester,
  ) async {
    Widget view(Color color) => MaterialApp(
      theme: trTheme(),
      home: Scaffold(
        body: ColoredBox(color: color, child: TrText('动态背景')),
      ),
    );
    await tester.pumpWidget(view(const Color(0xff1478e8)));
    expect(tester.widget<Text>(find.text('动态背景')).style!.color, Colors.white);
    await tester.pumpWidget(view(const Color(0xffffde72)));
    expect(
      tester.widget<Text>(find.text('动态背景')).style!.color,
      const Color(0xff202020),
    );
  });

  testWidgets('TrLongTextField supports controlled multi-line input', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    String? changed;
    await tester.pumpWidget(
      app(
        TrLongTextField(
          controller: controller,
          onChanged: (value) => changed = value,
        ),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.minLines, 5);
    expect(field.maxLines, 8);
    expect(field.keyboardType, TextInputType.multiline);
    await tester.enterText(find.byType(TextField), '第一段\n第二段');
    expect(controller.text, '第一段\n第二段');
    expect(changed, '第一段\n第二段');
  });

  testWidgets('TrMasonry can switch between lazy and eager item creation', (
    tester,
  ) async {
    var lazyBuilds = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 240,
            child: TrMasonry(
              minWidth: 120,
              animation: TrMasonryAnimation.none,
              itemCount: 100,
              itemBuilder: (_, index) {
                lazyBuilds++;
                return SizedBox(height: 60, child: Text('Lazy $index'));
              },
            ),
          ),
        ),
      ),
    );
    expect(lazyBuilds, lessThan(100));

    var eagerBuilds = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 240,
            child: TrMasonry(
              minWidth: 120,
              animation: TrMasonryAnimation.none,
              itemCount: 100,
              lazy: false,
              itemBuilder: (_, index) {
                eagerBuilds++;
                return SizedBox(height: 60, child: Text('Eager $index'));
              },
            ),
          ),
        ),
      ),
    );
    expect(eagerBuilds, 100);
  });

  testWidgets(
    'TrMasonry packs variable-height items into the shortest column',
    (tester) async {
      const heights = [50.0, 100.0, 70.0, 60.0];
      Widget view(double width) => MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            width: width,
            height: 500,
            child: TrMasonry(
              minWidth: 100,
              maxColumns: 2,
              gap: 12,
              itemCount: heights.length,
              itemBuilder: (_, index) => SizedBox(
                key: ValueKey('masonry-$index'),
                height: heights[index],
                child: Text('Masonry $index'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(view(300));
      final first = tester.getTopLeft(find.byKey(const ValueKey('masonry-0')));
      final firstSize = tester.getSize(find.byKey(const ValueKey('masonry-0')));
      final second = tester.getTopLeft(find.byKey(const ValueKey('masonry-1')));
      final secondSize = tester.getSize(
        find.byKey(const ValueKey('masonry-1')),
      );
      final third = tester.getTopLeft(find.byKey(const ValueKey('masonry-2')));
      final fourth = tester.getTopLeft(find.byKey(const ValueKey('masonry-3')));
      expect(firstSize.width, 144);
      expect(secondSize.width, 144);
      expect(first.dy, second.dy);
      expect(second.dx - (first.dx + firstSize.width), 12);
      expect(third.dx, first.dx);
      expect(third.dy, first.dy + heights[0] + 12);
      expect(fourth.dx, second.dx);
      expect(fourth.dy, second.dy + heights[1] + 12);

      await tester.pumpWidget(view(150));
      expect(
        tester.getSize(find.byKey(const ValueKey('masonry-0'))).width,
        150,
      );
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('masonry-1'))).dy,
        tester.getTopLeft(find.byKey(const ValueKey('masonry-0'))).dy +
            heights[0] +
            12,
      );
    },
  );
  testWidgets('TrMasonry loads more once near the end', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var count = 12;
    var loading = false;
    var hasMore = true;
    var calls = 0;
    late StateSetter rebuild;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            height: 300,
            child: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return TrMasonry(
                  controller: controller,
                  minWidth: 100,
                  maxColumns: 2,
                  gap: 10,
                  loadMoreThreshold: 80,
                  itemCount: count,
                  itemBuilder: (_, index) =>
                      SizedBox(height: 80, child: Text('Load $index')),
                  onLoadMore: () {
                    calls++;
                    setState(() => loading = true);
                  },
                  loading: loading,
                  hasMore: hasMore,
                );
              },
            ),
          ),
        ),
      ),
    );
    expect(calls, 0);
    expect(find.text('Load 0'), findsOneWidget);

    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    expect(calls, 1);
    expect(loading, isTrue);

    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    expect(calls, 1);
    expect(find.byType(TrProgress), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    rebuild(() {
      loading = false;
      count += 8;
      hasMore = false;
    });
    await tester.pump();
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    expect(find.text('Load 19'), findsOneWidget);
    expect(find.text('没有更多了'), findsOneWidget);
    expect(calls, 1);
  });
  testWidgets('TrMasonry shows empty, loading, error and retry states', (
    tester,
  ) async {
    var retries = 0;
    Widget view({
      required int count,
      bool loading = false,
      String? error,
      Widget? empty,
    }) => MaterialApp(
      theme: trTheme(),
      home: Scaffold(
        body: SizedBox(
          height: 300,
          child: TrMasonry(
            itemCount: count,
            itemBuilder: (_, index) =>
                SizedBox(height: 80, child: Text('Item $index')),
            loading: loading,
            error: error,
            empty: empty,
            onRetry: error == null ? null : () => retries++,
          ),
        ),
      ),
    );
    await tester.pumpWidget(view(count: 0, loading: true));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.pumpWidget(view(count: 0, empty: const Text('空空如也')));
    expect(find.text('空空如也'), findsOneWidget);
    await tester.pumpWidget(view(count: 0, error: '首屏加载失败'));
    expect(find.text('首屏加载失败'), findsOneWidget);
    await tester.tap(find.text('重试'));
    expect(retries, 1);
    await tester.pumpWidget(view(count: 3, error: '加载下一页失败'));
    expect(find.text('加载下一页失败'), findsOneWidget);
    await tester.tap(find.text('重试'));
    expect(retries, 2);
  });
  testWidgets('TrMasonry fills a short viewport automatically', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            height: 300,
            child: TrMasonry(
              minWidth: 100,
              maxColumns: 2,
              itemCount: 2,
              itemBuilder: (_, index) =>
                  SizedBox(height: 80, child: Text('Short $index')),
              onLoadMore: () => calls++,
              hasMore: true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(calls, 1);
    await tester.pump();
    expect(calls, 1);
  });
  testWidgets('TrMasonry fades by default when columns change', (tester) async {
    expect(
      TrMasonry(
        itemCount: 0,
        itemBuilder: (_, _) => const SizedBox(),
      ).animation,
      TrMasonryAnimation.fade,
    );
    final theme = trTheme();
    Widget view(double width, {TrMasonryAnimation? animation}) => MaterialApp(
      theme: theme,
      themeAnimationDuration: Duration.zero,
      home: Scaffold(
        body: SizedBox(
          width: width,
          height: 500,
          child: TrMasonry(
            animation: animation ?? TrMasonryAnimation.fade,
            minWidth: 100,
            maxColumns: 2,
            gap: 12,
            itemCount: 4,
            itemBuilder: (_, index) =>
                SizedBox(height: 50, child: Text('Fade $index')),
          ),
        ),
      ),
    );
    await tester.pumpWidget(view(300));
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(view(150));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(view(300, animation: TrMasonryAnimation.none));
    await tester.pumpAndSettle();
    await tester.pumpWidget(view(150, animation: TrMasonryAnimation.none));
    expect(tester.getTopLeft(find.text('Fade 1')).dx, closeTo(0, 0.01));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
  testWidgets('TrMasonry reflow slides items between layouts', (tester) async {
    const heights = [50.0, 100.0, 70.0, 60.0];
    final theme = trTheme();
    Widget view(double width) => MaterialApp(
      theme: theme,
      themeAnimationDuration: Duration.zero,
      home: Scaffold(
        body: SizedBox(
          width: width,
          height: 500,
          child: TrMasonry(
            animation: TrMasonryAnimation.reflow,
            minWidth: 100,
            maxColumns: 2,
            gap: 12,
            itemCount: heights.length,
            itemBuilder: (_, index) => SizedBox(
              key: ValueKey('motion-$index'),
              height: heights[index],
              child: Text('TrMotion $index'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(view(300));
    final origin = tester.getTopLeft(find.byKey(const ValueKey('motion-0')));
    final oldSecond = tester.getTopLeft(find.byKey(const ValueKey('motion-1')));
    expect(oldSecond.dx - origin.dx, 156);
    await tester.pumpWidget(view(150));
    final startSecond = tester.getTopLeft(
      find.byKey(const ValueKey('motion-1')),
    );
    expect(startSecond.dx, closeTo(oldSecond.dx, 0.01));
    expect(startSecond.dy, closeTo(oldSecond.dy, 0.01));
    await tester.pump(const Duration(milliseconds: 24));
    final midSecond = tester.getTopLeft(find.byKey(const ValueKey('motion-1')));
    expect(midSecond.dx, greaterThan(origin.dx));
    expect(midSecond.dx, lessThan(startSecond.dx));
    await tester.pumpAndSettle();
    final newSecond = tester.getTopLeft(find.byKey(const ValueKey('motion-1')));
    expect(newSecond.dx, closeTo(origin.dx, 0.01));
    expect(newSecond.dy, closeTo(origin.dy + heights[0] + 12, 0.01));
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pumpWidget(view(300));
    await tester.pumpAndSettle();
    final twoColumnSecond = tester.getTopLeft(
      find.byKey(const ValueKey('motion-1')),
    );
    await tester.pumpWidget(view(280));
    final sameColumnStart = tester.getTopLeft(
      find.byKey(const ValueKey('motion-1')),
    );
    expect(sameColumnStart.dx, closeTo(twoColumnSecond.dx, 0.01));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('motion-1'))).dx - origin.dx,
      closeTo(146, 0.01),
    );
  });
  testWidgets('TrMasonry reflow remains stable at a scrolled position', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final theme = trTheme();
    Widget view(double width) => MaterialApp(
      theme: theme,
      themeAnimationDuration: Duration.zero,
      home: Scaffold(
        body: SizedBox(
          width: width,
          height: 400,
          child: TrMasonry(
            animation: TrMasonryAnimation.reflow,
            controller: controller,
            minWidth: 100,
            maxColumns: 2,
            gap: 12,
            itemCount: 20,
            itemBuilder: (_, index) => SizedBox(
              key: ValueKey('scrolled-$index'),
              height: 60 + (index % 3) * 20,
              child: Text('Scrolled $index'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(view(300));
    await tester.pumpAndSettle();
    controller.jumpTo(200);
    await tester.pump();
    await tester.pumpWidget(view(150));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
  testWidgets('TrMasonry reflow snaps when animations are disabled', (
    tester,
  ) async {
    final theme = trTheme();
    Widget view(double width) => MaterialApp(
      theme: theme,
      themeAnimationDuration: Duration.zero,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: Scaffold(
        body: SizedBox(
          width: width,
          height: 500,
          child: TrMasonry(
            animation: TrMasonryAnimation.reflow,
            minWidth: 100,
            maxColumns: 2,
            gap: 12,
            itemCount: 2,
            itemBuilder: (_, index) =>
                SizedBox(height: 50, child: Text('Reduced $index')),
          ),
        ),
      ),
    );
    await tester.pumpWidget(view(300));
    await tester.pumpAndSettle();
    final oldSecond = tester.getTopLeft(find.text('Reduced 1'));
    await tester.pumpWidget(view(150));
    final snapped = tester.getTopLeft(find.text('Reduced 1'));
    expect(snapped.dx, lessThan(oldSecond.dx));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
  testWidgets('Disabled and pending buttons reject repeated submissions', (
    tester,
  ) async {
    var clicks = 0;
    for (final loading in [false, true]) {
      await tester.pumpWidget(
        app(TrButton('保存', loading: loading, onPressed: () => clicks++)),
      );
      await tester.tap(find.text('保存'));
      expect(clicks, 1);
      expect(
        find.byType(CircularProgressIndicator),
        loading ? findsOneWidget : findsNothing,
      );
    }
    await tester.pumpWidget(app(const TrButton('保存', onPressed: null)));
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
      isFalse,
    );
    await tester.pumpWidget(
      app(TrButton('重试', compact: true, onPressed: () {})),
    );
    expect(
      tester
          .widget<FilledButton>(find.byType(FilledButton))
          .style
          ?.minimumSize
          ?.resolve({}),
      const Size(64, 40),
    );
  });

  testWidgets('Links and tool buttons honor their style overrides', (
    tester,
  ) async {
    const muted = Color(0xff737373);
    await tester.pumpWidget(
      app(
        Column(
          children: [
            const TrLink(
              '路径链接',
              onTap: null,
              underline: false,
              foregroundColor: muted,
            ),
            const TrToolButton(
              LucideIcons.trash2,
              '删除',
              null,
              foregroundColor: muted,
            ),
          ],
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('路径链接')).style?.decoration,
      TextDecoration.none,
    );
    final linkButton = tester.widget<TextButton>(find.byType(TextButton));
    expect(linkButton.style?.foregroundColor?.resolve({}), muted);
    final toolButton = tester.widget<IconButton>(find.byType(IconButton));
    expect(toolButton.style?.foregroundColor?.resolve({}), muted);
  });

  testWidgets('Search reacts to external changes and reports a clear', (
    tester,
  ) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    final changes = <String>[];
    await tester.pumpWidget(
      app(TrSearchField(controller: text, onChanged: changes.add)),
    );
    expect(find.byTooltip('清空搜索'), findsNothing);
    text.text = 'abc';
    await tester.pump();
    await tester.tap(find.byTooltip('清空搜索'));
    await tester.pump();
    expect(changes, ['']);
    expect(text.text, isEmpty);
    expect(find.byTooltip('清空搜索'), findsNothing);
  });

  testWidgets('Password is initially private and can be revealed', (
    tester,
  ) async {
    final text = TextEditingController();
    addTearDown(text.dispose);
    await tester.pumpWidget(
      app(TrPasswordField(controller: text, onSubmit: () {}), dark: true),
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isTrue,
    );
    await tester.tap(find.byTooltip('显示密码'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isFalse,
    );
  });

  testWidgets('Switch and checkbox labels expose a single tap target', (
    tester,
  ) async {
    bool? checked;
    bool? enabled;
    await tester.pumpWidget(
      app(
        Column(
          children: [
            TrSwitch('通知', value: false, onChanged: (v) => enabled = v),
            TrCheckbox('归档', value: true, onChanged: (v) => checked = v),
            const TrCheckbox('未选中', value: false, onChanged: null),
          ],
        ),
      ),
    );
    await tester.tap(find.text('通知'));
    await tester.tap(find.text('归档'));
    expect(enabled, true);
    expect(checked, false);
    expect(
      tester.widget<Checkbox>(find.byType(Checkbox).last).onChanged,
      isNull,
    );
  });
  testWidgets('TrTabs uses one sliding thumb inside a shared track', (
    tester,
  ) async {
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 240,
              child: StatefulBuilder(
                builder: (_, setState) => TrTabs(
                  const ['全部', '待办', '完成'],
                  selected,
                  (index) => setState(() => selected = index),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final thumb = find.descendant(
      of: find.byType(TrTabs),
      matching: find.byType(AnimatedAlign),
    );
    expect(
      tester.widget<AnimatedAlign>(thumb).alignment,
      const Alignment(-1, 0),
    );
    expect(
      tester
          .widget<FractionallySizedBox>(
            find.descendant(
              of: find.byType(TrTabs),
              matching: find.byType(FractionallySizedBox),
            ),
          )
          .widthFactor,
      closeTo(1 / 3, 1e-9),
    );
    for (final button in tester.widgetList<TextButton>(
      find.descendant(
        of: find.byType(TrTabs),
        matching: find.byType(TextButton),
      ),
    )) {
      expect(button.style?.backgroundColor?.resolve({}), isNull);
      expect(button.style?.padding?.resolve({}), const EdgeInsets.all(2));
      expect(
        button.style?.overlayColor?.resolve({WidgetState.hovered}),
        isNot(Colors.transparent),
      );
    }
    expect(find.byKey(const ValueKey('tab-inset-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-inset-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-inset-2')), findsOneWidget);
    expect(
      tester
          .widget<Container>(find.byKey(const ValueKey('tr-tabs-track')))
          .padding,
      const EdgeInsets.all(5),
    );
    await tester.tap(find.text('待办'));
    await tester.pump();
    expect(selected, 1);
    expect(tester.widget<AnimatedAlign>(thumb).alignment, Alignment.center);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
  testWidgets('TrTabs fill available parent width', (tester) async {
    Widget host(Widget tabs) => MaterialApp(
      theme: trTheme(),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 320, child: tabs),
        ),
      ),
    );

    await tester.pumpWidget(host(TrTabs(const ['A', 'B'], 0, (_) {})));
    expect(tester.getSize(find.byType(TrTabs)).width, 320);
  });

  testWidgets(
    'Select returns a typed option and reflects the next parent value',
    (tester) async {
      int? chosen;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (_, update) => TrSelect<int>(
              options: const {1: '应用内', 2: '静默'},
              value: chosen,
              onChanged: (v) => update(() => chosen = v),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(MenuAnchor));
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemButton), findsNWidgets(2));
      expect(find.byType(TrRow), findsNWidgets(2));
      final itemInset = tester.widget<Padding>(
        find
            .ancestor(
              of: find.byType(MenuItemButton).first,
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(itemInset.padding, const EdgeInsets.all(4));
      await tester.tap(find.text('静默').last);
      await tester.pumpAndSettle();
      expect(chosen, 2);
      expect(find.text('静默'), findsOneWidget);
    },
  );

  testWidgets('Numeric badges collapse at zero and cap visible digits', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const Row(children: [TrBadge(0), TrBadge(3), TrBadge(123)])),
    );
    expect(find.text('0'), findsNothing);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    expect(find.bySemanticsLabel('123'), findsOneWidget);
  });

  testWidgets('Badge foreground can override automatic contrast', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const TrBadge(
          3,
          backgroundColor: Color(0xffff3b30),
          foregroundColor: Colors.white,
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('3')).style?.color, Colors.white);
  });

  testWidgets('Reduced motion takes precedence over local duration', (
    tester,
  ) async {
    for (final disabled in [true, false]) {
      await tester.pumpWidget(
        app(
          TrMotionScope(
            duration: const Duration(seconds: 1),
            child: MediaQuery(
              data: MediaQueryData(disableAnimations: disabled),
              child: Builder(
                builder: (context) =>
                    Text('${context.feedbackTime.inMilliseconds}'),
              ),
            ),
          ),
        ),
      );
      expect(find.text(disabled ? '0' : '360'), findsOneWidget);
    }
  });

  testWidgets('Dismiss and approve a destructive action', (tester) async {
    bool? result;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TrButton(
            '操作',
            onPressed: () async {
              result = await showTrConfirm(context, '删除草稿？', '删除后无法恢复', '删除');
            },
          ),
        ),
      ),
    );
    for (final accept in [false, true]) {
      await tester.tap(find.text('操作'));
      await tester.pumpAndSettle();
      if (accept) {
        await tester.tap(find.text('删除'));
      } else {
        await tester.tapAt(const Offset(4, 4));
      }
      await tester.pumpAndSettle();
      expect(result, accept);
    }
  });

  testWidgets('Stepper clamps at boundaries and disables the limit', (
    tester,
  ) async {
    int count = 3;
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (_, update) => TrStepper(
            value: count,
            min: 2,
            max: 5,
            step: 4,
            onChanged: (n) => update(() => count = n),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('增加'));
    await tester.pumpAndSettle();
    expect(count, 5);
    expect(
      tester.widget<IconButton>(find.byType(IconButton).last).onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip('减少'));
    await tester.pumpAndSettle();
    expect(count, 2);
    expect(
      tester.widget<IconButton>(find.byType(IconButton).first).onPressed,
      isNull,
    );
  });
  testWidgets('Multi-select uses the current fill on the first selection', (
    tester,
  ) async {
    Set<int> selected = {};
    Future<void> host(ThemeData theme) => tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, update) => TrMultiSelect<int>(
              options: const {1: '设计', 2: '开发', 3: '测试'},
              value: selected,
              maxSelected: 2,
              onChanged: (value) => update(() => selected = value),
            ),
          ),
        ),
      ),
    );
    void check(String label, bool selected) {
      final chip = tester.widget<FilterChip>(
        find.widgetWithText(FilterChip, label),
      );
      final fill = selected ? chip.selectedColor! : chip.backgroundColor!;
      expect(chip.selected, selected);
      final text = tester.widget<Text>(find.text(label));
      expect(text.style!.color, readableOn(fill), reason: label);
      if (selected) expect(chip.checkmarkColor, readableOn(fill));
    }

    await host(trTheme());
    check('设计', false);
    await tester.tap(find.widgetWithText(FilterChip, '设计'));
    await tester.pump();
    check('设计', true);
    await tester.pumpAndSettle();
    check('设计', true);
    check('开发', false);
    await tester.tap(find.widgetWithText(FilterChip, '开发'));
    await tester.pumpAndSettle();
    check('设计', true);
    check('开发', true);
    await host(trTheme(dark: true));
    await tester.pumpAndSettle();
    check('设计', true);
    await tester.tap(find.widgetWithText(FilterChip, '设计'));
    await tester.pumpAndSettle();
    check('设计', false);
    check('开发', true);
    await host(trTheme(background: const Color(0xff00b2ff)));
    await tester.pumpAndSettle();
    check('设计', false);
    check('开发', true);
  });

  testWidgets(
    'Multi-select copies its input and enforces the selection limit',
    (tester) async {
      final initial = {1};
      Set<int> selected = initial;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (_, update) => TrMultiSelect<int>(
              value: selected,
              options: const {1: 'A', 2: 'B', 3: 'C'},
              maxSelected: 2,
              onChanged: (n) => update(() => selected = n),
            ),
          ),
        ),
      );
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(selected, {1, 2});
      expect(initial, {1});
      expect(
        tester.widget<FilterChip>(find.byType(FilterChip).last).onSelected,
        isNull,
      );
      await tester.tap(find.byType(FilterChip).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();
      expect(selected, {2, 3});
    },
  );
  testWidgets(
    'Date is clamped to the supplied range and cancellation is silent',
    (tester) async {
      final chosen = <DateTime>[];
      await tester.pumpWidget(
        app(
          TrDatePicker(
            value: null,
            firstDate: DateTime(2001),
            lastDate: DateTime(2001, 1, 6),
            onChanged: chosen.add,
          ),
        ),
      );
      await tester.tap(find.text('选择日期'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(chosen, isEmpty);
      await tester.tap(find.text('选择日期'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(chosen, [DateTime(2001, 1, 6)]);
    },
  );
  testWidgets('Time and range pickers commit only confirmed values', (
    tester,
  ) async {
    final range = DateTimeRange(
      start: DateTime(2026, 5, 1),
      end: DateTime(2026, 5, 4),
    );
    DateTimeRange? dates;
    TimeOfDay? time;
    await tester.pumpWidget(
      app(
        Column(
          children: [
            TrTimePicker(
              value: const TimeOfDay(hour: 10, minute: 30),
              onChanged: (v) => time = v,
            ),
            TrDateRangePicker(value: range, onChanged: (v) => dates = v),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(TrTimePicker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(time, const TimeOfDay(hour: 10, minute: 30));
    await tester.tap(find.byType(TrDateRangePicker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(dates, range);
  });
  testWidgets('Pagination has disabled edges and a compact layout', (
    tester,
  ) async {
    int n = 1;
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (_, update) => TrPagination(
            page: n,
            pageCount: 8,
            onChanged: (v) => update(() => n = v),
          ),
        ),
      ),
    );
    expect(
      tester.widget<IconButton>(find.byType(IconButton).first).onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip('末页'));
    await tester.pumpAndSettle();
    expect(n, 8);
    expect(
      tester.widget<IconButton>(find.byType(IconButton).last).onPressed,
      isNull,
    );
    await tester.pumpWidget(
      app(
        Center(
          child: SizedBox(
            width: 190,
            child: TrPagination(page: n, pageCount: 8, onChanged: (v) => n = v),
          ),
        ),
      ),
    );
    expect(find.byTooltip('末页'), findsNothing);
    await tester.tap(find.byTooltip('上一页'));
    expect(n, 7);
  });
  for (final drawer in [true, false]) {
    testWidgets(
      '${drawer ? 'Drawer' : 'Sheet'} returns typed result and supports cancel',
      (tester) async {
        final results = <int?>[];
        Widget content(BuildContext ctx) =>
            TrButton('选择', onPressed: () => Navigator.pop(ctx, 42));
        await tester.pumpWidget(
          app(
            Builder(
              builder: (ctx) => TrButton(
                '打开',
                onPressed: () async {
                  final route = drawer
                      ? showTrDrawer<int>(ctx, title: '选项', builder: content)
                      : showTrSheet<int>(ctx, title: '选项', builder: content);
                  results.add(await route);
                },
              ),
            ),
          ),
        );
        for (final cancel in [true, false]) {
          await tester.tap(find.text('打开'));
          await tester.pumpAndSettle();
          await tester.tap(cancel ? find.byTooltip('关闭') : find.text('选择'));
          await tester.pumpAndSettle();
        }
        expect(results, [null, 42]);
      },
    );
  }
  testWidgets('Accordion retains local state when toggled', (tester) async {
    bool open = true;
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (_, update) => TrAccordion(
            title: 'Title',
            expanded: open,
            onChanged: (v) => update(() => open = v),
            child: const TrInput(),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Draft');
    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();
    expect(find.text('Draft'), findsNothing);
    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();
    expect(find.text('Draft'), findsOneWidget);
  });

  testWidgets('Autocomplete selects typed results from the keyboard', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      app(
        TrAutocomplete<String>(
          optionsBuilder: (v) =>
              ['apple', 'banana'].where((name) => name.startsWith(v.text)),
          onSelected: (v) => selected = v,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'ba');
    await tester.pumpAndSettle();
    expect(find.text('banana'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(selected, 'banana');
  });
  testWidgets('Tree separates expansion and selection', (tester) async {
    Set<int> open = {};
    int? selected;
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (_, update) => TrTree<int>(
            nodes: const [
              TrTreeNode(1, 'folder', children: [TrTreeNode(2, 'file')]),
            ],
            expanded: open,
            onExpanded: (v) => update(() => open = v),
            selected: selected,
            onSelected: (v) => update(() => selected = v),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('展开'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
    await tester.tap(find.text('file'));
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(open, {1});
    await tester.tap(find.byTooltip('折叠'));
    await tester.pumpAndSettle();
    expect(find.text('file'), findsNothing);
  });
  testWidgets('Carousel handles end of list and shorter replacements', (
    tester,
  ) async {
    int last = 0;
    Widget view(int count) => app(
      TrCarousel(
        children: [for (int i = 0; i < count; i++) Text('item $i')],
        onChanged: (v) => last = v,
      ),
    );
    await tester.pumpWidget(view(3));
    for (int i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('下一项'));
      await tester.pumpAndSettle();
    }
    expect(last, 2);
    expect(
      tester.widget<IconButton>(find.byType(IconButton).last).onPressed,
      isNull,
    );
    await tester.pumpWidget(view(1));
    await tester.pumpAndSettle();
    expect(find.text('item 0'), findsOneWidget);
    await tester.pumpWidget(view(0));
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsNothing);
  });
  testWidgets('Popup returns only enabled option keys', (tester) async {
    int? selected;
    await tester.pumpWidget(
      app(
        TrPopupMenu<int>(
          items: const {1: 'one', 2: 'two'},
          disabled: const {2},
          onSelected: (v) => selected = v,
        ),
      ),
    );
    await tester.tap(find.byTooltip('更多操作'));
    await tester.pumpAndSettle();
    expect(find.byType(TrRow), findsNWidgets(2));
    expect(find.byType(MenuItemButton), findsNWidgets(2));
    final itemInset = tester.widget<Padding>(
      find
          .ancestor(
            of: find.byType(MenuItemButton).first,
            matching: find.byType(Padding),
          )
          .first,
    );
    expect(itemInset.padding, const EdgeInsets.all(4));
    await tester.tap(find.text('two'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
    await tester.tap(find.text('one'));
    await tester.pumpAndSettle();
    expect(selected, 1);
  });
}
