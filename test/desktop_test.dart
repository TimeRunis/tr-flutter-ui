import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

Widget desktopApp(Widget child) => MaterialApp(
  theme: trTheme(),
  home: Scaffold(body: Center(child: child)),
);

void expectFrameRadius(WidgetTester tester, BorderRadiusGeometry radius) {
  final frame = find.byType(TrWindowFrame);
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: frame, matching: find.byType(DecoratedBox)).first,
  );
  final clip = tester.widget<ClipRRect>(
    find.descendant(of: frame, matching: find.byType(ClipRRect)).first,
  );
  expect((box.decoration as BoxDecoration).borderRadius, radius);
  expect(clip.borderRadius, radius);
}

void main() {
  testWidgets('root window follows host maximize and restore at desktop DPI', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.5;
    tester.view.physicalSize = const Size(2880, 1620);
    addTearDown(tester.view.reset);
    var maximized = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: StatefulBuilder(
          builder: (context, updateHost) => TrWindowFrame(
            title: '窗口',
            isMaximized: maximized,
            onToggleMaximize: () => updateHost(() => maximized = !maximized),
            child: const Scaffold(),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(TrWindowFrame)), const Size(1920, 1080));
    expectFrameRadius(tester, BorderRadius.circular(8));
    expect(
      tester.getSize(find.byTooltip('最大化')).height,
      closeTo(42 * 1.12, .001),
    );
    await tester.tap(find.byTooltip('最大化'));
    await tester.pump();
    expectFrameRadius(tester, BorderRadius.zero);
    await tester.tap(find.byTooltip('还原'));
    await tester.pump();
    expectFrameRadius(tester, BorderRadius.circular(8));
  });

  testWidgets('custom corners scale only on request and never when maximized', (
    tester,
  ) async {
    const radius = BorderRadiusDirectional.only(
      topStart: Radius.circular(6),
      bottomEnd: Radius.circular(12),
    );
    Future<void> pump({bool adaptive = false, bool maximized = false}) =>
        tester.pumpWidget(
          desktopApp(
            TrAdaptiveScope(
              componentScale: .85,
              child: TrWindowFrame(
                title: '自定义窗口',
                borderRadius: radius,
                adaptiveBorderRadius: adaptive,
                isMaximized: maximized,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );

    await pump();
    expectFrameRadius(tester, radius);
    expect(
      tester.getSize(find.byTooltip('关闭')).height,
      closeTo(42 * .85, .001),
    );
    await pump(adaptive: true);
    expectFrameRadius(tester, radius * .85);
    await pump(adaptive: true, maximized: true);
    expectFrameRadius(tester, BorderRadius.zero);
    await pump(adaptive: true);
    expectFrameRadius(tester, radius * .85);
  });

  testWidgets(
    'Window frame exposes caption actions and updates maximize icon',
    (tester) async {
      var maximized = false;
      await tester.pumpWidget(
        desktopApp(
          SizedBox(
            width: 480,
            height: 280,
            child: TrWindowFrame(
              title: '设置',
              isMaximized: maximized,
              onMinimize: () {},
              onToggleMaximize: () => maximized = !maximized,
              onClose: () {},
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      expect(find.byTooltip('最小化'), findsOneWidget);
      expect(find.byTooltip('最大化'), findsOneWidget);
      expect(find.byTooltip('关闭'), findsOneWidget);
      expect(tester.getSize(find.byTooltip('最大化')), const Size(46, 42));
      await tester.tap(find.byTooltip('最大化'));
      await tester.pump();
      expect(maximized, isTrue);
    },
  );

  testWidgets('Window frame title clears inherited text decoration', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: DefaultTextStyle(
          style: const TextStyle(decoration: TextDecoration.underline),
          child: SizedBox(
            width: 480,
            height: 280,
            child: TrWindowFrame(
              title: '无下划线标题',
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );

    final title = tester.widget<Text>(find.text('无下划线标题'));
    expect(title.style?.decoration, TextDecoration.none);
  });

  testWidgets('Menu bar runs a selected desktop command', (tester) async {
    String? selected;
    await tester.pumpWidget(
      desktopApp(
        TrMenuBar(
          menus: [
            TrMenuBarMenu(
              label: '文件',
              items: [
                TrMenuBarAction(label: '打开', onPressed: () => selected = '打开'),
              ],
            ),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byType(MenuBar)).height, 56);
    await tester.tap(find.text('文件'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(selected, '打开');
  });

  testWidgets('System tray preview exposes menu items', (tester) async {
    String? selected;
    await tester.pumpWidget(
      desktopApp(
        TrSystemTrayPreview(
          items: [
            TrTrayMenuItem(label: '打开主窗口', onPressed: () => selected = '打开主窗口'),
          ],
        ),
      ),
    );
    await tester.tap(find.byTooltip('打开托盘菜单'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('打开主窗口'));
    await tester.pumpAndSettle();
    expect(selected, '打开主窗口');
  });
}
