import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

const _target = ValueKey('toast-target');

Future<BuildContext> _host(
  WidgetTester tester, {
  double spacingScale = 1,
  TextDirection direction = TextDirection.ltr,
  VoidCallback? onTap,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: trTheme(),
      home: Scaffold(
        body: TrMotionScope(
          duration: Duration.zero,
          child: TrAdaptiveScope(
            spacingScale: spacingScale,
            child: Directionality(
              textDirection: direction,
              child: Center(
                child: TrButton('目标', key: _target, onPressed: onTap),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return tester.element(find.byKey(_target));
}

Rect _surface(WidgetTester tester, Finder content) => tester.getRect(
  find.ancestor(of: content, matching: find.byType(Material)).first,
);

void main() {
  testWidgets('default toast hugs its message and stays for three seconds', (
    tester,
  ) async {
    final context = await _host(tester);
    showTrToast(context, '已保存');
    await tester.pump();
    final text = find.text('已保存');
    final surface = _surface(tester, text);
    expect(surface.bottomCenter, const Offset(400, 584));
    expect(surface.width, tester.getSize(text).width + 24);
    expect(surface.height, tester.getSize(text).height + 20);
    await tester.pump(const Duration(milliseconds: 2999));
    expect(text, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(text, findsNothing);
  });

  testWidgets('all nine alignments coexist with adaptive insets', (
    tester,
  ) async {
    final context = await _host(tester, spacingScale: 1.5);
    const positions = [
      Alignment.topLeft,
      Alignment.topCenter,
      Alignment.topRight,
      Alignment.centerLeft,
      Alignment.center,
      Alignment.centerRight,
      Alignment.bottomLeft,
      Alignment.bottomCenter,
      Alignment.bottomRight,
    ];
    for (final position in positions) {
      showTrToast(context, position.toString(), alignment: position);
    }
    await tester.pump();
    for (final position in positions) {
      final text = find.text(position.toString());
      final surface = _surface(tester, text);
      expect(surface.width, tester.getSize(text).width + 36);
      expect(surface.height, tester.getSize(text).height + 30);
      expect(
        position.withinRect(surface),
        position.withinRect(const Rect.fromLTRB(24, 24, 776, 576)),
      );
    }
    hideTrToast(context, alignment: Alignment.center);
    await tester.pump();
    expect(find.text(Alignment.center.toString()), findsNothing);
    expect(find.text(Alignment.centerRight.toString()), findsOneWidget);
    hideTrToast(context);
    await tester.pump();
    expect(find.text(Alignment.centerRight.toString()), findsNothing);
  });

  testWidgets('custom content, padding and margin resolve once in RTL', (
    tester,
  ) async {
    final context = await _host(
      tester,
      spacingScale: 2,
      direction: TextDirection.rtl,
    );
    const key = ValueKey('custom');
    showTrToast(
      context,
      '被替换',
      alignment: AlignmentDirectional.topStart,
      margin: const EdgeInsetsDirectional.only(start: 9, top: 7),
      padding: const EdgeInsetsDirectional.only(start: 5, bottom: 2),
      messageWidget: const SizedBox(key: key, width: 64, height: 32),
    );
    await tester.pump();
    expect(find.text('被替换'), findsNothing);
    expect(
      _surface(tester, find.byKey(key)),
      const Rect.fromLTWH(708, 14, 74, 36),
    );
    expect(tester.getTopRight(find.byKey(key)), const Offset(772, 14));
    hideTrToast(context, alignment: Alignment.topRight);
    await tester.pump();
    expect(find.byKey(key), findsNothing);
  });

  testWidgets(
    'replacement restarts its timer and other positions stay usable',
    (tester) async {
      var taps = 0;
      final context = await _host(tester, onTap: () => taps++);
      showTrToast(context, '立即替换');
      showTrToast(context, '旧消息', duration: const Duration(seconds: 1));
      showTrToast(context, '顶部', alignment: Alignment.topCenter);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      showTrToast(context, '新消息', duration: const Duration(seconds: 2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('立即替换'), findsNothing);
      expect(find.text('旧消息'), findsNothing);
      expect(find.text('新消息'), findsOneWidget);
      await tester.tap(find.byKey(_target));
      expect(taps, 1);
      await tester.pump(const Duration(milliseconds: 1400));
      await tester.pump();
      expect(find.text('新消息'), findsNothing);
      expect(find.text('顶部'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('顶部'), findsNothing);
    },
  );

  testWidgets(
    'action can open a replacement without dismissing other feedback',
    (tester) async {
      final context = await _host(tester);
      var count = 0;
      showTrToast(
        context,
        '已归档',
        action: SnackBarAction(
          label: '撤销',
          onPressed: () {
            count++;
            showTrToast(context, '已撤销');
          },
        ),
      );
      showTrToast(context, '独立提示', alignment: Alignment.centerLeft);
      await tester.pumpAndSettle();
      await tester.tap(find.text('撤销'));
      await tester.pumpAndSettle();
      expect(count, 1);
      expect(find.text('已归档'), findsNothing);
      expect(find.text('已撤销'), findsOneWidget);
      expect(find.text('独立提示'), findsOneWidget);
    },
  );

  testWidgets('long messages wrap inside safe edges above the keyboard', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    tester.view.padding = const FakeViewPadding(top: 40, left: 6);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    addTearDown(tester.view.reset);
    final context = await _host(tester);
    final message = '这是一段很长的文字。' * 50;
    showTrToast(
      context,
      message,
      action: SnackBarAction(label: '重试', onPressed: () {}),
    );
    await tester.pumpAndSettle();
    final surface = _surface(tester, find.text(message));
    expect(surface.left, greaterThanOrEqualTo(22));
    expect(surface.right, lessThanOrEqualTo(304));
    expect(surface.top, greaterThanOrEqualTo(56));
    expect(surface.bottom, 264);
    expect(
      tester.getSize(find.text(message)).height,
      greaterThan(surface.height),
    );
    await tester.ensureVisible(find.text('重试'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);
  });
}
