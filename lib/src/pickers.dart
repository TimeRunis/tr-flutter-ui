import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart' show HitTestResult;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart'
    show RenderBox, RenderObject, RendererBinding;

import 'adaptive.dart';
import 'controls.dart';
import 'row.dart';
import 'theme.dart';
import 'display.dart';
import 'text.dart';

class _PickerField extends StatelessWidget {
  const _PickerField(this.icon, this.text, this.onTap, {this.textWidget});
  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  final Widget? textWidget;

  @override
  Widget build(BuildContext context) => TrRow(
    leading: TrIcon(icon, color: context.ui.muted, size: 18),
    title: DefaultTextStyle.merge(
      style: TextStyle(
        color: onTap == null ? context.ui.muted : context.ui.ink,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      child: textWidget ?? TrText(text, autoContrast: false),
    ),
    trailing: TrIcon(
      LucideIcons.chevronDown,
      color: context.ui.muted,
      size: 16,
    ),
    onTap: onTap,
    enabled: onTap != null,
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    spacing: 12,
    minHeight: 48,
    borderRadius: BorderRadius.circular(13),
    backgroundColor: context.ui.canvas,
    borderColor: context.ui.line,
  );
}

Future<T?> _showLivePickerDialog<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool useSafeArea = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<T>(
    DialogRoute<T>(
      context: context,
      // Keep the root app theme live while retaining local inherited themes.
      themes: themes,
      useSafeArea: useSafeArea,
      builder: (routeContext) => Theme(
        data: _adaptivePickerTheme(routeContext),
        child: builder(routeContext),
      ),
    ),
  );
}

ThemeData _adaptivePickerTheme(BuildContext context) {
  final theme = Theme.of(context);
  return theme.copyWith(
    textTheme: trAdaptiveTextTheme(context, theme.textTheme),
  );
}

class _DatePickerHoverInset extends StatefulWidget {
  const _DatePickerHoverInset({required this.child, this.entryMode});

  final Widget child;
  final ValueListenable<DatePickerEntryMode>? entryMode;

  @override
  State<_DatePickerHoverInset> createState() => _DatePickerHoverInsetState();
}

class _DatePickerHoverInsetState extends State<_DatePickerHoverInset> {
  final _stackKey = GlobalKey();
  Rect? _hoverRect;

  @override
  void initState() {
    super.initState();
    widget.entryMode?.addListener(_handleEntryModeChanged);
  }

  @override
  void didUpdateWidget(covariant _DatePickerHoverInset oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entryMode != widget.entryMode) {
      oldWidget.entryMode?.removeListener(_handleEntryModeChanged);
      widget.entryMode?.addListener(_handleEntryModeChanged);
    }
  }

  @override
  void dispose() {
    widget.entryMode?.removeListener(_handleEntryModeChanged);
    super.dispose();
  }

  void _handleEntryModeChanged() => setState(() => _hoverRect = null);

  void _updateHover(Offset position, int viewId) {
    final root = _stackKey.currentContext?.findRenderObject();
    if (root is! RenderBox || !root.hasSize) return;

    final renderRects = <RenderObject, Rect>{};

    void visit(Element element) {
      final widget = element.widget;
      if (widget is InkResponse && widget.onTap != null) {
        final renderObject = element.findRenderObject();
        if (renderObject is RenderBox && renderObject.hasSize) {
          final localPosition = renderObject.globalToLocal(position);
          if ((Offset.zero & renderObject.size).contains(localPosition)) {
            final topLeft = root.globalToLocal(
              renderObject.localToGlobal(Offset.zero),
            );
            final bottomRight = root.globalToLocal(
              renderObject.localToGlobal(
                renderObject.size.bottomRight(Offset.zero),
              ),
            );
            renderRects[renderObject] = Rect.fromPoints(topLeft, bottomRight);
          }
        }
      }
      element.visitChildElements(visit);
    }

    context.visitChildElements(visit);
    final hitTest = HitTestResult();
    RendererBinding.instance.hitTestInView(hitTest, position, viewId);
    Rect? nearest;
    for (final entry in hitTest.path) {
      final target = entry.target;
      if (target is RenderObject) {
        nearest = renderRects[target];
        if (nearest != null) break;
      }
    }
    if (_hoverRect != nearest) setState(() => _hoverRect = nearest);
  }

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final datePickerTheme = DatePickerTheme.of(context);
    final hoverRect = _hoverRect?.deflate(4);
    final theme = Theme.of(context);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final isInputMode =
        widget.entryMode?.value == DatePickerEntryMode.input ||
        widget.entryMode?.value == DatePickerEntryMode.inputOnly;
    final compactHeader =
        isLandscape && (isInputMode || widget.entryMode == null);
    final defaultCompactStyle = theme.textTheme.headlineSmall?.copyWith(
      fontSize: context.trAdaptive.fontSize(18),
    );
    final compactStyle =
        datePickerTheme.headerHeadlineStyle?.copyWith(
          fontSize: context.trAdaptive.text * 18,
        ) ??
        defaultCompactStyle;
    final compactRangeStyle =
        datePickerTheme.rangePickerHeaderHeadlineStyle?.copyWith(
          fontSize: context.trAdaptive.text * 18,
        ) ??
        defaultCompactStyle;
    final dateHoverColor = WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.hovered)) return Colors.transparent;
      return null;
    });
    final datePickerData = datePickerTheme.copyWith(
      dayOverlayColor: dateHoverColor,
      yearOverlayColor: dateHoverColor,
      rangeSelectionOverlayColor: dateHoverColor,
      headerHeadlineStyle: compactHeader && widget.entryMode != null
          ? compactStyle
          : null,
      rangePickerHeaderHeadlineStyle: compactHeader && widget.entryMode == null
          ? compactRangeStyle
          : null,
    );
    return Theme(
      data: theme.copyWith(
        textTheme: compactHeader && widget.entryMode != null
            ? theme.textTheme.copyWith(headlineSmall: compactStyle)
            : theme.textTheme,
        visualDensity: context.trAdaptive.visualDensity,
        hoverColor: Colors.transparent,
        iconButtonTheme: IconButtonThemeData(
          style: ButtonStyle(overlayColor: dateHoverColor),
        ),
        textButtonTheme: TextButtonThemeData(
          style: ButtonStyle(overlayColor: dateHoverColor),
        ),
      ),
      child: DatePickerTheme(
        data: datePickerData,
        child: MouseRegion(
          onEnter: (event) => _updateHover(event.position, event.viewId),
          onHover: (event) => _updateHover(event.position, event.viewId),
          onExit: (_) => setState(() => _hoverRect = null),
          child: Stack(
            key: _stackKey,
            clipBehavior: Clip.none,
            children: [
              widget.child,
              if (hoverRect != null && !hoverRect.isEmpty)
                Positioned.fromRect(
                  rect: hoverRect,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      key: const ValueKey('tr-date-picker-hover-inset'),
                      decoration: BoxDecoration(
                        color: ui.ink.withValues(alpha: .045),
                        borderRadius: BorderRadius.circular(
                          hoverRect.shortestSide.clamp(0, 10),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class TrDatePicker extends StatelessWidget {
  const TrDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.hint = '选择日期',
    this.format,
    this.hintWidget,
  });
  final DateTime? value, firstDate, lastDate;
  final String hint;
  final Widget? hintWidget;
  final String Function(DateTime)? format;
  final ValueChanged<DateTime>? onChanged;
  @override
  Widget build(BuildContext context) {
    final first = DateUtils.dateOnly(firstDate ?? DateTime(1900));
    final last = DateUtils.dateOnly(lastDate ?? DateTime(2100, 12, 31));
    assert(!first.isAfter(last));
    final initial = DateUtils.dateOnly(value ?? DateTime.now());
    return _PickerField(
      LucideIcons.calendarDays,
      value == null
          ? hint
          : format?.call(value!) ??
                MaterialLocalizations.of(context).formatMediumDate(value!),
      onChanged == null
          ? null
          : () async {
              final entryMode = ValueNotifier(DatePickerEntryMode.calendar);
              DateTime? next;
              try {
                next = await _showLivePickerDialog<DateTime>(
                  context,
                  (_) => _DatePickerHoverInset(
                    entryMode: entryMode,
                    child: DatePickerDialog(
                      initialDate: initial.isBefore(first)
                          ? first
                          : initial.isAfter(last)
                          ? last
                          : initial,
                      firstDate: first,
                      lastDate: last,
                      onDatePickerModeChange: (mode) => entryMode.value = mode,
                    ),
                  ),
                );
              } finally {
                entryMode.dispose();
              }
              if (context.mounted && next != null) onChanged!(next);
            },
      textWidget: value == null ? hintWidget : null,
    );
  }
}

class TrTimePicker extends StatelessWidget {
  const TrTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.hint = '选择时间',
    this.hintWidget,
  });
  final TimeOfDay? value;
  final String hint;
  final Widget? hintWidget;
  final ValueChanged<TimeOfDay>? onChanged;
  @override
  Widget build(BuildContext context) => _PickerField(
    LucideIcons.clock,
    value?.format(context) ?? hint,
    onChanged == null
        ? null
        : () async {
            final next = await _showLivePickerDialog<TimeOfDay>(
              context,
              (_) => TimePickerDialog(initialTime: value ?? TimeOfDay.now()),
            );
            if (context.mounted && next != null) onChanged!(next);
          },
    textWidget: value == null ? hintWidget : null,
  );
}

class TrDateRangePicker extends StatelessWidget {
  const TrDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.hint = '选择日期范围',
    this.hintWidget,
  });
  final DateTimeRange? value;
  final String hint;
  final Widget? hintWidget;
  final DateTime? firstDate, lastDate;
  final ValueChanged<DateTimeRange>? onChanged;
  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context).formatCompactDate;
    final first = DateUtils.dateOnly(firstDate ?? DateTime(1900));
    final last = DateUtils.dateOnly(lastDate ?? DateTime(2100, 12, 31));
    assert(!first.isAfter(last));
    final valid =
        value != null &&
        !DateUtils.dateOnly(value!.start).isBefore(first) &&
        !DateUtils.dateOnly(value!.end).isAfter(last);
    return _PickerField(
      LucideIcons.calendarRange,
      value == null ? hint : '${date(value!.start)} – ${date(value!.end)}',
      onChanged == null
          ? null
          : () async {
              final next = await _showLivePickerDialog<DateTimeRange>(
                context,
                (_) => _DatePickerHoverInset(
                  child: DateRangePickerDialog(
                    firstDate: first,
                    lastDate: last,
                    initialDateRange: valid ? value : null,
                  ),
                ),
                useSafeArea: false,
              );
              if (context.mounted && next != null) onChanged!(next);
            },
      textWidget: value == null ? hintWidget : null,
    );
  }
}

class TrStepper extends StatelessWidget {
  const TrStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.label,
  }) : assert(min <= value && value <= max),
       assert(step > 0);
  final int min, max, step, value;
  final ValueChanged<int>? onChanged;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Material(
      shape: RoundedRectangleBorder(
        side: BorderSide(color: context.ui.line),
        borderRadius: BorderRadius.circular(
          context.trAdaptive.componentSize(14),
        ),
      ),
      color: context.ui.canvas,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TrToolButton(
            LucideIcons.minus,
            '减少',
            value <= min || onChanged == null
                ? null
                : () => onChanged!((value - step).clamp(min, max)),
            size: 16,
          ),
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: context.trAdaptive.componentSize(48),
              ),
              child: TrText(
                '$value',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          TrToolButton(
            LucideIcons.plus,
            '增加',
            value >= max || onChanged == null
                ? null
                : () => onChanged!((value + step).clamp(min, max)),
            size: 16,
          ),
        ],
      ),
    ),
  );
}

class TrMultiSelect<T extends Object> extends StatelessWidget {
  const TrMultiSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.maxSelected,
    this.labelBuilder,
  }) : assert(maxSelected == null || maxSelected > 0);
  final Map<T, String> options;
  final Set<T> value;
  final ValueChanged<Set<T>>? onChanged;
  final int? maxSelected;

  /// Use `TrText(label, autoContrast: false)` to inherit the chip's state color.
  final Widget Function(T value, String label)? labelBuilder;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final adaptive = context.trAdaptive;
    final selectedInk = readableOn(ui.ink);
    final normalInk = readableOn(ui.canvas);
    final atLimit = maxSelected != null && value.length >= maxSelected!;

    Widget chip(T key, String label) {
      final selected = value.contains(key);
      return FilterChip(
        // FilterChip animates its Ink independently of the label. Sampling
        // that ancestor here would use the previous selection's background.
        label:
            labelBuilder?.call(key, label) ??
            TrText(label, autoContrast: false),
        labelStyle: TextStyle(
          color: selected ? selectedInk : normalInk,
          fontSize: 14,
        ),
        checkmarkColor: selectedInk,
        selectedColor: ui.ink,
        backgroundColor: ui.canvas,
        shape: const StadiumBorder(),
        side: BorderSide(color: selected ? ui.ink : ui.line),
        selected: selected,
        onSelected: onChanged == null || (!selected && atLimit)
            ? null
            : (next) {
                final result = Set<T>.of(value);
                if (next) {
                  result.add(key);
                } else {
                  result.remove(key);
                }
                onChanged!(result);
              },
      );
    }

    return Theme(
      data: Theme.of(context).copyWith(visualDensity: adaptive.visualDensity),
      child: Wrap(
        spacing: adaptive.space(8),
        runSpacing: adaptive.space(6),
        children: [
          for (final option in options.entries) chip(option.key, option.value),
        ],
      ),
    );
  }
}

class TrRangeSlider extends StatelessWidget {
  const TrRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.labels,
    this.onChangeEnd,
  });
  final RangeValues values;
  final double min, max;
  final int? divisions;
  final RangeLabels? labels;
  final ValueChanged<RangeValues>? onChanged, onChangeEnd;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context)
        .copyWith(visualDensity: context.trAdaptive.visualDensity),
    child: RangeSlider(
      values: values,
      min: min,
      max: max,
      divisions: divisions,
      labels: labels,
      activeColor: context.accent,
      inactiveColor: context.ui.line,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  );
}

class TrRating extends StatelessWidget {
  const TrRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
  }) : assert(count > 0 && value >= 0 && value <= count);
  final int value, count;
  final ValueChanged<int>? onChanged;
  @override
  Widget build(BuildContext context) => Wrap(
    children: [
      for (int i = 1; i <= count; i++)
        Semantics(
          selected: i <= value,
          child: TrToolButton(
            i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
            '$i / $count',
            onChanged == null ? null : () => onChanged!(i),
            foregroundColor: i <= value ? context.accent : context.ui.muted,
            size: 25,
          ),
        ),
    ],
  );
}
