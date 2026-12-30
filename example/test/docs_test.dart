import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';
import 'package:tr_ui_docs/catalog.dart';
import 'package:tr_ui_docs/main.dart';
import 'package:tr_ui_docs/pages.dart';

void setSize(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 850);
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Every catalog id resolves to its compiled demo and source asset',
    () async {
      expect(catalog, hasLength(entries.length));
      for (final item in entries) {
        expect(groups, contains(item.group));
        expect(item.properties, isNotEmpty);
        final source = await rootBundle.loadString(item.source);
        expect(
          source,
          contains('class ${item.demo.runtimeType} '),
          reason: item.id,
        );
      }
      expect(
        await rootBundle.loadString('assets/agent.md'),
        contains('tr_flutter_ui'),
      );
    },
  );

  for (final width in [320.0, 1280.0]) {
    testWidgets(
      'Gallery at $width, filters, component routing and color mode',
      (tester) async {
        setSize(tester, width);
        await tester.pumpWidget(const DocsApp());
        await tester.pumpAndSettle();
        expect(find.text('组件总览'), findsWidgets);
        await tester.tap(find.widgetWithText(TextButton, '基础'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('avatar')), findsNothing);
        await tester.tap(find.byKey(const ValueKey('button')));
        await tester.pumpAndSettle();
        expect(find.byType(DetailPage), findsOneWidget);
        await tester.tap(find.byTooltip('切换深色'));
        await tester.pumpAndSettle();
        expect(tester.element(find.byType(DetailPage)).ui.dark, isTrue);
        await tester.runAsync(() async {
          await rootBundle.loadString(catalog['button']!.source);
        });
        await tester.tap(find.text('源码'));
        await tester.pump();
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();
        expect(find.byType(SelectableText), findsWidgets);
      },
    );
  }

  testWidgets('Gallery preview text style follows dark theme changes', (
    tester,
  ) async {
    setSize(tester, 1280);
    await tester.pumpWidget(const DocsApp());
    await tester.pumpAndSettle();
    final scrollable = find
        .descendant(
          of: find.byType(CustomScrollView).first,
          matching: find.byType(Scrollable),
        )
        .first;
    final label = find.text('接收通知');
    await tester.scrollUntilVisible(label, 160, scrollable: scrollable);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(label).style?.color, const TrPalette(false).ink);

    await tester.tap(find.byTooltip('切换深色'));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(label).style?.color, const TrPalette(true).ink);
  });

  testWidgets('Gallery mounts offscreen previews when they enter view', (
    tester,
  ) async {
    setSize(tester, 1280);
    await tester.pumpWidget(const DocsApp());
    await tester.pumpAndSettle();
    final tray = find.byKey(const ValueKey('system_tray'));
    expect(tray, findsNothing);

    final scrollable = find
        .descendant(
          of: find.byType(CustomScrollView).first,
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(tray, 220, scrollable: scrollable);
    expect(tray, findsOneWidget);

    await tester.tap(find.byTooltip('切换深色'));
    await tester.pumpAndSettle();
    expect(tester.element(tray).ui.dark, isTrue);
  });

  testWidgets(
    'Gallery grid fills its parent and previews recolor on theme change',
    (tester) async {
      setSize(tester, 1600);
      await tester.pumpWidget(const DocsApp());
      await tester.pumpAndSettle();

      final viewport = find.byType(CustomScrollView).first;
      final viewportWidth = tester.getSize(viewport).width;
      expect(viewportWidth, greaterThan(1120));
      final tileWidth = tester
          .getSize(find.byKey(const ValueKey('button')))
          .width;
      expect(tileWidth, closeTo((viewportWidth - 40) / 3, .1));

      await tester.tap(find.byTooltip('切换深色'));
      await tester.pumpAndSettle();
      final primary = tester.widget<FilledButton>(
        find
            .descendant(
              of: find.byKey(const ValueKey('button')),
              matching: find.byType(FilledButton),
            )
            .first,
      );
      expect(
        primary.style!.backgroundColor!.resolve({}),
        const TrPalette(true).ink,
      );
      expect(
        primary.style!.foregroundColor!.resolve({}),
        readableOn(const TrPalette(true).ink),
      );
    },
  );

  testWidgets(
    'Global color setting updates and resets the preview background',
    (tester) async {
      setSize(tester, 1280);
      await tester.pumpWidget(const DocsApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('个性化颜色'));
      await tester.pumpAndSettle();
      final plane = find.bySemanticsLabel('饱和度与明度');
      expect(plane, findsOneWidget);
      final size = tester.getSize(plane);
      await tester.tapAt(tester.getTopLeft(plane) + Offset(size.width * .8, 8));
      await tester.pumpAndSettle();
      expect(
        tester.element(find.byType(DocsShell)).ui.canvas,
        isNot(const TrPalette(false).canvas),
      );

      await tester.tapAt(tester.getTopLeft(plane) + const Offset(4, 4));
      await tester.pumpAndSettle();
      final sampleFinder = find.text('TrText 会根据此背景自动选择文字对比色');
      final sampleText = tester.widget<Text>(sampleFinder);
      final sampleBox = tester.widget<DecoratedBox>(
        find
            .ancestor(of: sampleFinder, matching: find.byType(DecoratedBox))
            .first,
      );
      final sampleColor = (sampleBox.decoration as BoxDecoration).color!;
      expect(sampleText.style?.color, readableOn(sampleColor));

      await tester.tap(find.text('恢复默认'));
      await tester.pumpAndSettle();
      expect(
        tester.element(find.byType(DocsShell)).accent,
        const TrPalette(false).ink,
      );
    },
  );

  testWidgets(
    'Shortcut searches class names, opens result and resets example',
    (tester) async {
      setSize(tester, 1160);
      await tester.pumpWidget(const DocsApp());
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.byType(TextField),
        ),
        'TrCheckbox',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TrMenuRow, '复选框'));
      await tester.pumpAndSettle();
      expect(find.text('全选'), findsOneWidget);
      await tester.tap(find.text('全选'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TrCheckbox>(find.byType(TrCheckbox).first).value,
        isTrue,
      );
      await tester.tap(find.byTooltip('重置示例'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TrCheckbox>(find.byType(TrCheckbox).first).value,
        isNull,
      );
    },
  );

  testWidgets('Deep links, panel route and browser navigation', (tester) async {
    setSize(tester, 375);
    await tester.pumpWidget(const DocsApp());
    await tester.pumpAndSettle();
    Future<void> route(String path) async {
      final router = tester.widget<Router<Object>>(find.byType(Router<Object>));
      await (router.routeInformationProvider!
              as PlatformRouteInformationProvider)
          .didPushRouteInformation(RouteInformation(uri: Uri.parse(path)));
      await tester.pumpAndSettle();
    }

    await route('/dialog');
    await tester.tap(find.text('编辑名称'));
    await tester.pumpAndSettle();
    expect(find.byType(TrPanelDialog), findsOneWidget);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(find.byType(TrPanelDialog), findsNothing);
    await route('/examples');
    await tester.tap(find.byKey(const ValueKey('login')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('登录'));
    await tester.pumpAndSettle();
    expect(find.text('请填写账号和密码'), findsOneWidget);
    await route('/');
    expect(find.text('组件总览'), findsWidgets);
  });

  testWidgets('Global API page documents public helpers and container rules', (
    tester,
  ) async {
    setSize(tester, 375);
    await tester.pumpWidget(const DocsApp());
    await tester.pumpAndSettle();
    final router = tester.widget<Router<Object>>(find.byType(Router<Object>));
    await (router.routeInformationProvider! as PlatformRouteInformationProvider)
        .didPushRouteInformation(RouteInformation(uri: Uri.parse('/api')));
    await tester.pumpAndSettle();

    for (final text in [
      'TrAdaptiveScope(child: …)',
      'trTheme({dark, primary, background})',
      'TrTextVariant.h1 – h6',
      'TrIconSize.h1 – h6',
      'showTrToast(context, message)',
      'hideTrToast(context, alignment: …)',
      'TrColumn · 内容分组',
      'TrRow · 信息行',
      '嵌套与留白',
    ]) {
      expect(
        find.descendant(
          of: find.byType(GlobalApiPage),
          matching: find.text(text),
        ),
        findsOneWidget,
        reason: text,
      );
    }
    expect(
      find.descendant(
        of: find.byType(GlobalApiPage),
        matching: find.text('完整示例'),
      ),
      findsWidgets,
    );
    final navLinks = tester.widget<TrColumn>(
      find.byKey(const ValueKey('api-nav-links')),
    );
    expect(navLinks.children, hasLength(1));
    expect(navLinks.padding, const EdgeInsets.symmetric(vertical: 8));
    final navButtons = navLinks.children.single as Wrap;
    expect(navButtons.children, hasLength(8));
    expect(navButtons.spacing, greaterThan(0));
    expect(navButtons.runSpacing, greaterThan(0));
    expect(find.byType(TrBusy), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gallery filter labels keep the theme CJK font fallback', (
    tester,
  ) async {
    setSize(tester, 1280);
    await tester.pumpWidget(const DocsApp());
    await tester.pumpAndSettle();

    final label = tester.widget<Text>(find.text('基础'));
    expect(label.style?.fontFamilyFallback, contains('Noto Sans CJK SC'));
  });

  testWidgets('Text demo toggles the public bold parameter', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(body: catalog['text']!.demo),
      ),
    );
    final sample = find.text('品牌蓝背景上的自动对比文字');
    expect(tester.widget<Text>(sample).style!.fontWeight, FontWeight.bold);

    await tester.tap(find.text('加粗正文'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(sample).style!.fontWeight, FontWeight.normal);
  });

  testWidgets('Toast demo previews custom text, positions and duration', (
    tester,
  ) async {
    setSize(tester, 480);
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(body: catalog['toast']!.demo),
      ),
    );
    await tester.enterText(find.byType(TextField), '保存成功');
    await tester.tap(find.byTooltip('减少'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('右上'));
    await tester.pumpAndSettle();
    final toast = find.widgetWithText(TrText, '保存成功');
    expect(tester.getCenter(toast).dx, greaterThan(240));
    expect(tester.getCenter(toast).dy, lessThan(100));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(toast, findsNothing);

    await tester.tap(find.text('附带撤销操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('顶部'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('撤销'));
    await tester.pumpAndSettle();
    expect(find.text('已撤销'), findsOneWidget);
    await tester.tap(find.text('关闭全部提示'));
    await tester.pumpAndSettle();
    expect(find.text('已撤销'), findsNothing);
  });

  testWidgets('Window demo keeps the chosen radius across window states', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(body: catalog['window_frame']!.demo),
      ),
    );
    TrWindowFrame frame() =>
        tester.widget<TrWindowFrame>(find.byType(TrWindowFrame));
    expect(frame().adaptiveBorderRadius, isFalse);
    await tester.tap(find.byTooltip('增加'));
    await tester.tap(find.text('圆角跟随组件缩放'));
    await tester.pumpAndSettle();
    expect(frame().adaptiveBorderRadius, isTrue);
    expect(frame().borderRadius, BorderRadius.circular(10));
    await tester.tap(find.byTooltip('最大化'));
    await tester.pumpAndSettle();
    expect(frame().isMaximized, isTrue);
    await tester.tap(find.byTooltip('还原'));
    await tester.pumpAndSettle();
    expect(frame().isMaximized, isFalse);
    expect(frame().borderRadius, BorderRadius.circular(10));
  });

  testWidgets(
    'Table sorting, filtering, empty results and pagination stay in sync',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: trTheme(),
          home: Scaffold(body: catalog['records']!.demo),
        ),
      );
      expect(find.text('照片'), findsOneWidget);
      await tester.tap(find.byTooltip('下一页'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
      await tester.tap(find.text('数量'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);
      expect(find.text('音效'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '图标');
      await tester.pumpAndSettle();
      expect(find.text('1 / 1'), findsOneWidget);
      expect(find.text('32'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'none');
      await tester.pumpAndSettle();
      expect(find.text('没有匹配的记录'), findsOneWidget);
      expect(find.byType(TrPagination), findsNothing);
      await tester.tap(find.byTooltip('清空搜索'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);
    },
  );
  testWidgets('Row is registered, padded, selectable and works when disabled', (
    tester,
  ) async {
    var taps = 0;
    bool selected = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, update) => TrRow(
              title: const Text('本地数据'),
              subtitle: const Text('只在此设备保留'),
              leading: const Icon(LucideIcons.history),
              trailing: const Icon(LucideIcons.chevronDown),
              selected: selected,
              onTap: () => update(() {
                taps++;
                selected = !selected;
              }),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(TrRow)).height, greaterThanOrEqualTo(64));
    await tester.tap(find.text('本地数据'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.widget<TrRow>(find.byType(TrRow)).selected, isTrue);
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(dark: true),
        home: Scaffold(
          body: TrRow(
            title: const Text('禁用状态'),
            enabled: false,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('禁用状态'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
  for (final item in entries) {
    testWidgets('${item.id} fits the narrow detail page in both themes', (
      tester,
    ) async {
      setSize(tester, 320);
      for (final dark in [false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: TrPalette(dark).theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(dark ? 1.4 : 1)),
              child: child!,
            ),
            themeAnimationDuration: Duration.zero,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: DetailPage(entry: item, go: (_) {}),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: item.id);
      }
    });
  }
}
