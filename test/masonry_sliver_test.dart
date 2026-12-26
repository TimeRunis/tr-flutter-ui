import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

void main() {
  testWidgets('TrMasonrySliver can switch lazy item creation', (tester) async {
    var lazyBuilds = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: Scaffold(
          body: SizedBox(
            height: 220,
            child: CustomScrollView(
              slivers: [
                TrMasonrySliver(
                  minWidth: 110,
                  animation: TrMasonryAnimation.none,
                  itemCount: 100,
                  itemBuilder: (_, index) {
                    lazyBuilds++;
                    return SizedBox(height: 64, child: Text('$index'));
                  },
                ),
              ],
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
            height: 220,
            child: CustomScrollView(
              slivers: [
                TrMasonrySliver(
                  minWidth: 110,
                  animation: TrMasonryAnimation.none,
                  itemCount: 100,
                  lazy: false,
                  itemBuilder: (_, index) {
                    eagerBuilds++;
                    return SizedBox(height: 64, child: Text('$index'));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(eagerBuilds, 100);
  });

  testWidgets('TrMasonrySliver 按自然高度分列，并随可用宽度重排', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(430, 800);
    addTearDown(tester.view.reset);

    Widget app() => MaterialApp(
      theme: trTheme(),
      home: Scaffold(
        body: TrAdaptiveScope(
          componentScale: 1,
          spacingScale: 1,
          textScale: 1,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: TrMasonrySliver(
                  minWidth: 120,
                  maxColumns: 3,
                  gap: 10,
                  itemCount: 4,
                  itemBuilder: (_, index) => SizedBox(
                    key: ValueKey('ms-$index'),
                    height: [40.0, 80.0, 60.0, 50.0][index],
                    child: Text('$index'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final r0 = tester.getRect(find.byKey(const ValueKey('ms-0')));
    final r1 = tester.getRect(find.byKey(const ValueKey('ms-1')));
    final r2 = tester.getRect(find.byKey(const ValueKey('ms-2')));
    final r3 = tester.getRect(find.byKey(const ValueKey('ms-3')));
    expect(r1.left, greaterThan(r0.right));
    expect(r2.left, greaterThan(r1.right));
    expect(r3.left, r0.left);
    expect(r3.top, greaterThan(r0.bottom));

    // Narrowing to one column triggers the reflow animation and settles cleanly.
    tester.view.physicalSize = const Size(270, 800);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    await tester.pumpAndSettle();
    final narrow0 = tester.getRect(find.byKey(const ValueKey('ms-0')));
    final narrow1 = tester.getRect(find.byKey(const ValueKey('ms-1')));
    expect(narrow1.left, narrow0.left);
    expect(narrow1.top, greaterThan(narrow0.bottom));
    expect(tester.takeException(), isNull);
  });
}
