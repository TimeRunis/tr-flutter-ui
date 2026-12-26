import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

const _probeKey = ValueKey('live-theme-probe');

class _ThemeHost extends StatefulWidget {
  const _ThemeHost({super.key, required this.builder});

  final Widget Function(BuildContext context) builder;

  @override
  State<_ThemeHost> createState() => _ThemeHostState();
}

class _ThemeHostState extends State<_ThemeHost> {
  bool dark = false;

  void toggleTheme() => setState(() => dark = !dark);

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: trTheme(dark: dark),
    home: Scaffold(body: Builder(builder: widget.builder)),
  );
}

class _PaletteProbe extends StatelessWidget {
  const _PaletteProbe({super.key});

  @override
  Widget build(BuildContext context) =>
      Text('当前主题文字', style: TextStyle(color: context.ui.ink));
}

void main() {
  testWidgets('open drawer and sheet follow live theme changes', (
    tester,
  ) async {
    final key = GlobalKey<_ThemeHostState>();
    await tester.pumpWidget(
      _ThemeHost(
        key: key,
        builder: (context) => Column(
          children: [
            TextButton(
              key: const ValueKey('open-drawer'),
              onPressed: () => showTrDrawer<void>(
                context,
                title: '抽屉',
                builder: (_) => const _PaletteProbe(key: _probeKey),
              ),
              child: const Text('打开抽屉'),
            ),
            TextButton(
              key: const ValueKey('open-sheet'),
              onPressed: () => showTrSheet<void>(
                context,
                title: '底部面板',
                builder: (_) => const _PaletteProbe(key: _probeKey),
              ),
              child: const Text('打开面板'),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('open-drawer')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Material>(find.byKey(const ValueKey('tr-drawer-surface')))
          .color,
      const TrPalette(false).canvas,
    );
    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Material>(find.byKey(const ValueKey('tr-drawer-surface')))
          .color,
      const TrPalette(true).canvas,
    );
    expect(_probeColor(tester), const TrPalette(true).ink);
    await _popRoute(tester, find.byKey(const ValueKey('tr-drawer-surface')));

    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-sheet')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Material>(find.byKey(const ValueKey('tr-sheet-surface')))
          .color,
      const TrPalette(false).canvas,
    );
    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Material>(find.byKey(const ValueKey('tr-sheet-surface')))
          .color,
      const TrPalette(true).canvas,
    );
    expect(_probeColor(tester), const TrPalette(true).ink);
  });

  testWidgets('confirm and panel content update after theme changes', (
    tester,
  ) async {
    final key = GlobalKey<_ThemeHostState>();
    await tester.pumpWidget(
      _ThemeHost(
        key: key,
        builder: (context) => Column(
          children: [
            TextButton(
              key: const ValueKey('open-confirm'),
              onPressed: () => showTrConfirm(
                context,
                '确认',
                '详情',
                '继续',
                detailWidget: const _PaletteProbe(key: _probeKey),
              ),
              child: const Text('打开确认框'),
            ),
            TextButton(
              key: const ValueKey('open-panel'),
              onPressed: () => showTrPanel<void>(
                context: context,
                builder: (_) => const _PaletteProbe(key: _probeKey),
              ),
              child: const Text('打开面板'),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('open-confirm')));
    await tester.pumpAndSettle();
    expect(_probeColor(tester), const TrPalette(false).ink);
    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    expect(_probeColor(tester), const TrPalette(true).ink);
    await _popRoute(tester, find.byKey(_probeKey));

    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-panel')));
    await tester.pumpAndSettle();
    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    expect(_probeColor(tester), const TrPalette(true).ink);
  });

  testWidgets('date, range and time picker dialogs follow live theme', (
    tester,
  ) async {
    final key = GlobalKey<_ThemeHostState>();
    await tester.pumpWidget(
      _ThemeHost(
        key: key,
        builder: (context) => Column(
          children: [
            TrDatePicker(value: DateTime(2026, 1, 2), onChanged: (_) {}),
            TrDateRangePicker(
              value: DateTimeRange(
                start: DateTime(2026, 1, 2),
                end: DateTime(2026, 1, 5),
              ),
              onChanged: (_) {},
            ),
            TrTimePicker(
              value: const TimeOfDay(hour: 9, minute: 30),
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.byType(TrDatePicker));
    await tester.pumpAndSettle();
    _expectPickerBackground(
      tester,
      DatePickerDialog,
      const TrPalette(false).soft,
    );
    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    _expectPickerBackground(
      tester,
      DatePickerDialog,
      const TrPalette(true).soft,
    );
    await _popRoute(tester, find.byType(DatePickerDialog));

    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TrDateRangePicker));
    await tester.pumpAndSettle();
    _expectPickerBackground(
      tester,
      DateRangePickerDialog,
      const TrPalette(false).soft,
    );
    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    _expectPickerBackground(
      tester,
      DateRangePickerDialog,
      const TrPalette(true).soft,
    );
    await _popRoute(tester, find.byType(DateRangePickerDialog));

    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TrTimePicker));
    await tester.pumpAndSettle();
    _expectPickerBackground(
      tester,
      TimePickerDialog,
      const TrPalette(false).soft,
    );
    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    _expectPickerBackground(
      tester,
      TimePickerDialog,
      const TrPalette(true).soft,
    );
  });

  testWidgets('toast content and surface update with the current palette', (
    tester,
  ) async {
    final key = GlobalKey<_ThemeHostState>();
    await tester.pumpWidget(
      _ThemeHost(
        key: key,
        builder: (context) => TextButton(
          onPressed: () => showTrToast(
            context,
            '提示',
            messageWidget: const _PaletteProbe(key: _probeKey),
          ),
          child: const Text('显示提示'),
        ),
      ),
    );

    await tester.tap(find.text('显示提示'));
    await tester.pumpAndSettle();
    expect(_probeColor(tester), const TrPalette(false).ink);
    key.currentState!.toggleTheme();
    await tester.pumpAndSettle();
    expect(_probeColor(tester), const TrPalette(true).ink);

    final material = tester.widget<Material>(
      find
          .ancestor(of: find.byKey(_probeKey), matching: find.byType(Material))
          .first,
    );
    expect(material.color, const TrPalette(true).ink);
  });
}

Color _probeColor(WidgetTester tester) =>
    tester.widget<Text>(find.text('当前主题文字')).style!.color!;

Future<void> _popRoute(WidgetTester tester, Finder routeContent) async {
  Navigator.of(tester.element(routeContent)).pop();
  await tester.pumpAndSettle();
}

void _expectPickerBackground(
  WidgetTester tester,
  Type pickerType,
  Color expected,
) {
  final picker = find.byType(pickerType);
  expect(picker, findsOneWidget);
  final dialog = tester.widget<Dialog>(
    find.descendant(of: picker, matching: find.byType(Dialog)).first,
  );
  expect(dialog.backgroundColor, expected);
}
