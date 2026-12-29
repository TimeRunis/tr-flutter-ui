import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

Widget desktopApp(Widget child) => MaterialApp(
  theme: trTheme(),
  home: Scaffold(body: Center(child: child)),
);

void main() {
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
