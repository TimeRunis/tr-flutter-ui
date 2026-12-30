import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';
import 'package:tr_ui_docs/catalog.dart';

void main() {
  testWidgets('floating navigation demo adjusts and restores glass settings', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SingleChildScrollView(child: catalog['filters']!.demo),
        ),
      ),
    );
    TrFloatingFilters filters() =>
        tester.widget<TrFloatingFilters>(find.byType(TrFloatingFilters));
    expect(filters().glassStyle.refractiveIndex, 1.5);
    tester.widget<TrSlider>(find.byType(TrSlider)).onChanged!(1.9);
    await tester.pump();
    expect(filters().glassStyle.refractiveIndex, 1.9);
    await tester.tap(find.text('更多玻璃参数'));
    await tester.pumpAndSettle();
    expect(find.byType(TrSlider), findsNWidgets(8));
    tester.widget<TrSlider>(find.byType(TrSlider).last).onChanged!(.3);
    await tester.pump();
    expect(filters().glassStyle.lensExpansion, .3);
    expect(filters().glassStyle.refractiveIndex, 1.9);
    await tester.ensureVisible(find.text('恢复默认参数'));
    await tester.tap(find.text('恢复默认参数'));
    await tester.pumpAndSettle();
    expect(filters().glassStyle, const TrLiquidGlassStyle());
  });

  // Run in the consuming app so Flutter uses the package-qualified shader asset.
  testWidgets(
    'the packaged shader updates each optical setting during a drag',
    (tester) async {
      final style = ValueNotifier(const TrLiquidGlassStyle(blurSigma: 0));
      addTearDown(style.dispose);
      const key = ValueKey('glass-preview');
      await tester.pumpWidget(
        MaterialApp(
          theme: trTheme(),
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 210,
              child: RepaintBoundary(
                key: key,
                child: ValueListenableBuilder(
                  valueListenable: style,
                  builder: (_, value, _) => TrFloatingFilters(
                    const [
                      TrFilterTab('A', LucideIcons.inbox),
                      TrFilterTab('B', LucideIcons.star),
                      TrFilterTab('C', LucideIcons.settings),
                    ],
                    0,
                    (_) {},
                    glass: true,
                    glassStyle: value,
                    pageBuilder: (_, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final snapshots = find.descendant(
        of: find.byType(TrFloatingFilters),
        matching: find.byType(SnapshotWidget),
      );
      final controller = tester.widget<SnapshotWidget>(snapshots).controller;
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(key),
      );
      Future<Uint8List?> pixels() => tester.runAsync(() async {
        final image = await boundary.toImage();
        try {
          return (await image.toByteData())!.buffer.asUint8List();
        } finally {
          image.dispose();
        }
      });
      final gesture = await tester.startGesture(const Offset(170, 40));
      await gesture.moveBy(const Offset(-85, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(controller.allowSnapshotting, isTrue);
      final original = await pixels();
      expect(original, isNotNull);
      final defaults = style.value;
      for (final change in {
        'refractiveIndex': defaults.copyWith(refractiveIndex: 2.2),
        'centerZoom': defaults.copyWith(centerZoom: .25),
        'edgeWidth': defaults.copyWith(edgeWidth: 0),
        'edgeDisplacement': defaults.copyWith(edgeDisplacement: 0),
        'dispersion': defaults.copyWith(dispersion: 0),
      }.entries) {
        style.value = change.value;
        await tester.pump();
        final adjusted = await pixels();
        expect(adjusted, isNotNull);
        expect(listEquals(original, adjusted), isFalse, reason: change.key);
      }
      style.value = defaults;
      await tester.pump();
      expect(listEquals(original, await pixels()), isTrue);
      style.value = style.value.copyWith(refractiveIndex: 1);
      await tester.pump();
      expect(controller.allowSnapshotting, isFalse);
      expect(find.byKey(const ValueKey('liquid-lens')), findsOneWidget);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'multi-select demo contrasts the first and second chip independently',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: trTheme(),
          home: Scaffold(body: catalog['multi_select']!.demo),
        ),
      );
      for (final label in ['设计', '开发']) {
        await tester.tap(find.widgetWithText(FilterChip, label));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.text(label)).style!.color,
          Colors.white,
        );
      }
      expect(tester.widget<Text>(find.text('设计')).style!.color, Colors.white);
      await tester.tap(find.widgetWithText(FilterChip, '设计'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('设计')).style!.color,
        const Color(0xff202020),
      );
    },
  );
}
