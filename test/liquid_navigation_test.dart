import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

void main() {
  testWidgets('液态玻璃导航条点击切换、透镜动画与选中文字颜色', (tester) async {
    var index = 0;
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            extendBody: true,
            body: const ColoredBox(
              color: Color(0xffd7e8f8),
              child: SizedBox.expand(),
            ),
            bottomNavigationBar: TrLiquidGlassNavigationBar(
              items: const [
                TrDestination('发现', LucideIcons.compass),
                TrDestination('关注', LucideIcons.users),
                TrDestination('搜索', LucideIcons.search),
                TrDestination('设置', LucideIcons.settings),
              ],
              index: index,
              onChanged: (next) {
                calls++;
                setState(() => index = next);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold));
    Color labelColor(String label) =>
        tester.widget<Text>(find.text(label)).style!.color!;
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(labelColor('发现'), context.accent);
    expect(labelColor('关注'), context.ui.ink);

    await tester.tap(find.text('搜索'));
    await tester.pump();
    expect(calls, 1);
    expect(labelColor('搜索'), context.accent);
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.byKey(const ValueKey('liquid-lens')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(labelColor('搜索'), context.accent);
    expect(labelColor('发现'), context.ui.ink);
    expect(find.byKey(const ValueKey('liquid-lens')), findsNothing);

    await tester.tap(find.text('搜索'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('液态玻璃导航条在 320 宽度下容纳四项导航', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          bottomNavigationBar: TrLiquidGlassNavigationBar(
            items: const [
              TrDestination('发现', LucideIcons.compass),
              TrDestination('关注', LucideIcons.users),
              TrDestination('搜索', LucideIcons.search),
              TrDestination('设置', LucideIcons.settings),
            ],
            index: 0,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final label in const ['发现', '关注', '搜索', '设置']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
      tester.getSize(find.byType(TrLiquidGlassNavigationBar)).width,
      320,
    );
  });
}
