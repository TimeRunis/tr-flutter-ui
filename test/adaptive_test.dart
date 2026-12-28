import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

void main() {
  test('responsive scales stay within the documented width range', () {
    final narrow = TrAdaptiveScale.forWidth(360);
    final reference = TrAdaptiveScale.forWidth(1280);
    final wide = TrAdaptiveScale.forWidth(1920);

    expect(narrow.component, .82);
    expect(narrow.icon, .82);
    expect(narrow.spacing, .8);
    expect(narrow.text, .94);
    expect(narrow.lineHeight, 1);
    expect(narrow.letterSpacing, .94);
    expect(reference.component, 1);
    expect(reference.spacing, 1);
    expect(reference.text, 1);
    expect(wide.component, 1.12);
    expect(wide.icon, 1.12);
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
            iconScale: 1.1,
            spacingScale: 1,
            textScale: 1.1,
            lineHeightScale: 1.2,
            letterSpacingScale: 1.3,
            child: Column(
              children: [
                TrText(
                  '自定义文字',
                  style: TextStyle(fontSize: 20, letterSpacing: 2, height: 1.5),
                ),
                TrText('默认行高', style: TextStyle(fontSize: 20)),
                TrAdaptiveScope(
                  lineHeightScale: 1,
                  child: TrText('行高基准', style: TextStyle(fontSize: 20)),
                ),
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
    final style = tester.widget<Text>(find.text('自定义文字')).style!;
    expect(style.letterSpacing, closeTo(2.6, .001));
    expect(style.height, closeTo(1.8, .001));
    final defaultLineHeight = tester
        .widget<Text>(find.text('默认行高'))
        .style!
        .height!;
    final baselineLineHeight = tester
        .widget<Text>(find.text('行高基准'))
        .style!
        .height!;
    expect(defaultLineHeight, closeTo(baselineLineHeight * 1.2, .001));
    expect(tester.widget<Icon>(find.byType(Icon)).size, closeTo(19.8, .001));
  });

  testWidgets('adaptive sizing can be disabled for a subtree', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TrAdaptiveScope(
            enabled: false,
            componentScale: 1.4,
            iconScale: 1.3,
            spacingScale: 1.2,
            textScale: 1.1,
            lineHeightScale: 1.2,
            child: Column(
              children: [
                TrText(
                  '固定文字',
                  style: TextStyle(fontSize: 20, letterSpacing: 2, height: 1.5),
                ),
                TrIcon(LucideIcons.star, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('固定文字'));
    expect(text.style!.fontSize, 20);
    expect(text.style!.letterSpacing, 2);
    expect(text.style!.height, 1.5);
    expect(tester.widget<Icon>(find.byType(Icon)).size, 18);
  });

  testWidgets('TrIcon supports a fixed logical-pixel size', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TrIcon(LucideIcons.star, size: 26, adaptiveSize: false),
        ),
      ),
    );
    expect(tester.widget<Icon>(find.byType(Icon)).size, 26);
  });

  testWidgets('TrText variants use framework typography roles', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: TrText('标题', variant: TrTextVariant.heading)),
      ),
    );
    expect(
      tester.widget<Text>(find.text('标题')).style!.fontSize,
      closeTo(26 * .94, .001),
    );
  });

  testWidgets('heading and icon presets use their own scale exactly once', (
    tester,
  ) async {
    const levels = [
      (TrTextVariant.h1, 32, TrIconSize.h1, 32),
      (TrTextVariant.h2, 26, TrIconSize.h2, 28),
      (TrTextVariant.h3, 22, TrIconSize.h3, 24),
      (TrTextVariant.h4, 20, TrIconSize.h4, 20),
      (TrTextVariant.h5, 17, TrIconSize.h5, 18),
      (TrTextVariant.h6, 15, TrIconSize.h6, 16),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TrAdaptiveScope(
            textScale: 1.25,
            iconScale: .75,
            child: Column(
              children: [
                for (final (variant, _, size, _) in levels) ...[
                  TrText(variant.name, variant: variant),
                  TrIcon(LucideIcons.house, size: size),
                ],
                const TrIcon(LucideIcons.star),
                const TrIcon(
                  LucideIcons.bell,
                  size: TrIconSize.h2,
                  adaptiveSize: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final icons = tester
        .widgetList<Icon>(find.byIcon(LucideIcons.house))
        .toList();
    for (final (index, level) in levels.indexed) {
      final (variant, fontSize, _, iconSize) = level;
      final style = tester.widget<Text>(find.text(variant.name)).style!;
      expect(style.fontSize, fontSize * 1.25);
      expect(style.fontWeight, FontWeight.w600);
      expect(icons[index].size, iconSize * .75);
    }
    expect(tester.widget<Icon>(find.byIcon(LucideIcons.star)).size, 18 * .75);
    expect(tester.widget<Icon>(find.byIcon(LucideIcons.bell)).size, 28);
  });

  testWidgets('bold overrides only the weight, including for indented text', (
    tester,
  ) async {
    const custom = TextStyle(
      fontSize: 21,
      fontWeight: FontWeight.w300,
      color: Colors.teal,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DefaultTextStyle(
            style: TextStyle(fontWeight: FontWeight.w500),
            child: Column(
              children: [
                TrText('继承'),
                TrText('自定义', variant: TrTextVariant.h1, style: custom),
                TrText(
                  '加粗',
                  variant: TrTextVariant.h1,
                  style: custom,
                  bold: true,
                ),
                TrText('常规', variant: TrTextVariant.h2, bold: false),
                TrText('缩进', firstLineIndentEm: 2, bold: true),
              ],
            ),
          ),
        ),
      ),
    );
    TextStyle styleOf(String text) =>
        tester.widget<Text>(find.text(text)).style!;
    expect(styleOf('继承').fontWeight, FontWeight.w500);
    expect(styleOf('自定义').fontWeight, FontWeight.w300);
    expect(styleOf('加粗').fontWeight, FontWeight.bold);
    expect(styleOf('加粗').fontSize, 21);
    expect(styleOf('加粗').color, Colors.teal);
    expect(styleOf('常规').fontWeight, FontWeight.normal);
    expect(
      tester.widget<Text>(find.byType(Text).last).style!.fontWeight,
      FontWeight.bold,
    );
  });

  testWidgets('TrColumn applies responsive container padding by default', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TrColumn(children: [SizedBox(key: Key('column-child'))]),
        ),
      ),
    );
    final paddings = tester
        .widgetList<Padding>(find.byType(Padding))
        .map((padding) => padding.padding);
    expect(paddings, contains(const EdgeInsets.all(12.8)));
  });

  testWidgets('adaptive app bar keeps preferred size in sync with the scope', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    late TrAppBar appBar;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            appBar: appBar = TrAppBar.adaptive(context, '标题'),
            body: const SizedBox.expand(),
          ),
        ),
      ),
    );

    expect(appBar.preferredSize.height, closeTo(56 * .82, .001));
    expect(tester.widget<AppBar>(find.byType(AppBar)).toolbarHeight, 56 * .82);
  });
}
