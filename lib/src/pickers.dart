import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'controls.dart';
import 'theme.dart';

class _PickerField extends StatelessWidget {
  const _PickerField(this.icon, this.text, this.onTap);
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    child: Material(
      color: context.ui.canvas,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: context.ui.line),
        borderRadius: BorderRadius.circular(13),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: context.ui.muted, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    color: onTap == null ? context.ui.muted : context.ui.ink,
                    fontSize: 14,
                  ),
                ),
              ),
              Icon(LucideIcons.chevronDown, color: context.ui.muted, size: 16),
            ],
          ),
        ),
      ),
    ),
  );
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
  });
  final DateTime? value, firstDate, lastDate;
  final String hint;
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
              final next = await showDatePicker(
                context: context,
                initialDate: initial.isBefore(first)
                    ? first
                    : initial.isAfter(last)
                    ? last
                    : initial,
                firstDate: first,
                lastDate: last,
              );
              if (context.mounted && next != null) onChanged!(next);
            },
    );
  }
}

class TrTimePicker extends StatelessWidget {
  const TrTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.hint = '选择时间',
  });
  final TimeOfDay? value;
  final String hint;
  final ValueChanged<TimeOfDay>? onChanged;
  @override
  Widget build(BuildContext context) => _PickerField(
    LucideIcons.clock,
    value?.format(context) ?? hint,
    onChanged == null
        ? null
        : () async {
            final next = await showTimePicker(
              context: context,
              initialTime: value ?? TimeOfDay.now(),
            );
            if (context.mounted && next != null) onChanged!(next);
          },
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
  });
  final DateTimeRange? value;
  final String hint;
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
              final next = await showDateRangePicker(
                context: context,
                firstDate: first,
                lastDate: last,
                initialDateRange: valid ? value : null,
              );
              if (context.mounted && next != null) onChanged!(next);
            },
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
        borderRadius: BorderRadius.circular(14),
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
              constraints: const BoxConstraints(minWidth: 48),
              child: Text(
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
  }) : assert(maxSelected == null || maxSelected > 0);
  final Map<T, String> options;
  final Set<T> value;
  final ValueChanged<Set<T>>? onChanged;
  final int? maxSelected;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 6,
    children: [
      for (final option in options.entries)
        FilterChip(
          label: Text(option.value),
          labelStyle: TextStyle(
            color: value.contains(option.key)
                ? context.ui.canvas
                : context.ui.ink,
            fontSize: 14,
          ),
          checkmarkColor: context.ui.canvas,
          selectedColor: context.ui.ink,
          backgroundColor: context.ui.canvas,
          shape: const StadiumBorder(),
          side: BorderSide(
            color: value.contains(option.key)
                ? context.ui.ink
                : context.ui.line,
          ),
          selected: value.contains(option.key),
          onSelected:
              onChanged == null ||
                  (!value.contains(option.key) &&
                      maxSelected != null &&
                      value.length >= maxSelected!)
              ? null
              : (selected) {
                  final result = Set<T>.of(value);
                  if (selected) {
                    result.add(option.key);
                  } else {
                    result.remove(option.key);
                  }
                  onChanged!(result);
                },
        ),
    ],
  );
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
  Widget build(BuildContext context) => RangeSlider(
    values: values,
    min: min,
    max: max,
    divisions: divisions,
    labels: labels,
    activeColor: context.accent,
    inactiveColor: context.ui.line,
    onChanged: onChanged,
    onChangeEnd: onChangeEnd,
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
          child: IconButton(
            tooltip: '$i / $count',
            onPressed: onChanged == null ? null : () => onChanged!(i),
            icon: Icon(
              i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
              color: i <= value ? context.accent : context.ui.muted,
              size: 25,
            ),
          ),
        ),
    ],
  );
}
