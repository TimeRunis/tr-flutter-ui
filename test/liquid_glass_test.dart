import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

void main() {
  test('glass defaults preserve the original lens and validate overrides', () {
    const style = TrLiquidGlassStyle();
    expect(style.refractiveIndex, 1.5);
    expect(style.centerZoom, .105);
    expect(style.edgeWidth, 22);
    expect(style.edgeDisplacement, 12);
    expect(style.dispersion, 3.2);
    expect(style.blurSigma, 20);
    expect(style.tintOpacity, 1);
    expect(style.lensExpansion, 1);
    expect(() => style.copyWith(refractiveIndex: .9), throwsAssertionError);
    expect(() => style.copyWith(centerZoom: 1.1), throwsAssertionError);
    expect(() => style.copyWith(edgeWidth: -1), throwsAssertionError);
    expect(() => style.copyWith(edgeDisplacement: -1), throwsAssertionError);
    expect(() => style.copyWith(dispersion: -1), throwsAssertionError);
    expect(() => style.copyWith(blurSigma: double.nan), throwsAssertionError);
    expect(() => style.copyWith(tintOpacity: -1), throwsAssertionError);
    expect(() => style.copyWith(lensExpansion: -1), throwsAssertionError);
  });

  Widget host(
    TrLiquidGlassStyle style, {
    bool glass = true,
    bool reduceMotion = false,
  }) => MaterialApp(
    theme: trTheme(),
    home: Scaffold(
      body: TrMotionScope(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 400),
        child: TrFloatingFilters(
          const [
            TrFilterTab('A', LucideIcons.inbox),
            TrFilterTab('B', LucideIcons.star),
          ],
          0,
          (_) {},
          glass: glass,
          glassStyle: style,
          pageBuilder: (_, i) => Center(child: TrText('页面 $i')),
        ),
      ),
    ),
  );

  final lens = find.byKey(const ValueKey('liquid-lens'));
  final tab = find.byKey(const ValueKey('floating-tab-0'));
  final bar = find.byKey(const ValueKey('floating-bar-surface'));

  testWidgets('glass surface and moving lens respond to live changes', (
    tester,
  ) async {
    const style = TrLiquidGlassStyle(
      refractiveIndex: 1,
      blurSigma: 0,
      tintOpacity: .5,
      lensExpansion: 0,
    );
    await tester.pumpWidget(host(style));
    expect(find.byType(BackdropFilter), findsNothing);
    final box = tester.widget<DecoratedBox>(bar).decoration as BoxDecoration;
    expect((box.gradient! as LinearGradient).colors[0].a, closeTo(.49, .001));
    final tabSize = tester.getSize(tab);
    final gesture = await tester.startGesture(tester.getCenter(tab));
    await gesture.moveBy(const Offset(45, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.getSize(lens), tabSize);
    await tester.pumpWidget(
      host(style.copyWith(lensExpansion: .5, blurSigma: 9)),
    );
    expect(tester.getSize(lens).height, tabSize.height + 16);
    expect(tester.getSize(tab), tabSize);
    expect(find.byType(BackdropFilter), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(lens, findsNothing);
    await tester.pumpWidget(host(style, glass: false));
    final plain = tester.widget<DecoratedBox>(bar).decoration as BoxDecoration;
    expect(plain.gradient, isNull);
    expect(plain.color, const TrPalette(false).canvas);
  });

  testWidgets('reduced motion still allows paging without the lifted lens', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const TrLiquidGlassStyle(), reduceMotion: true),
    );
    expect(find.byType(BackdropFilter), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('floating-tab-1')));
    await tester.pump();
    expect(lens, findsNothing);
    expect(find.text('页面 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
