import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';
import 'package:tr_ui_docs/demos/masonry.dart';

void main() {
  testWidgets('MasonryDemo loads the next page near the bottom', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: trTheme(),
        home: const Scaffold(body: Center(child: MasonryDemo())),
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('13'), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('13'), findsOneWidget);
  });
}
