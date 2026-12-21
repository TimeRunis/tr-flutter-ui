import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

Widget app(Widget body, {bool dark = false}) => MaterialApp(
  theme: Palette(dark).theme,
  home: Scaffold(
    body: Center(child: SizedBox(width: 320, child: body)),
  ),
);

void main() {
  test('Palette and contrast follow the client defaults', () {
    const light = Palette(false), dark = Palette(true);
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
  test('Readable ink prefers white on saturated mid-tone fills', () {
    expect(readableOn(const Color(0xff1478e8)), Colors.white);
    expect(readableOn(const Color(0xffe53935)), Colors.white);
    expect(readableOn(const Color(0xff3b9cff)), const Color(0xff202020));
    expect(readableOn(const Color(0xffffde72)), const Color(0xff202020));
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
  testWidgets('Blue primary buttons automatically use white text', (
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
      app(PasswordField(controller: text, onSubmit: () {}), dark: true),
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
      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();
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

  testWidgets('Reduced motion takes precedence over local duration', (
    tester,
  ) async {
    for (final disabled in [true, false]) {
      await tester.pumpWidget(
        app(
          MotionScope(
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
              result = await confirm(context, '删除草稿？', '删除后无法恢复', '删除');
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
      await tester.tap(find.text('A'));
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
    await tester.tap(find.text('two'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
    await tester.tap(find.text('one'));
    await tester.pumpAndSettle();
    expect(selected, 1);
  });
}
