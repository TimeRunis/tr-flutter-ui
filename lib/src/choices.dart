import 'package:material_ui/material_ui.dart';

import 'theme.dart';

class TrSwitch extends StatelessWidget {
  const TrSwitch(
    this.label, {
    super.key,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: Text(label, style: const TextStyle(fontSize: 14)),
    subtitle: subtitle == null
        ? null
        : Text(subtitle!, style: context.ui.caption),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
    activeTrackColor: context.accent,
    activeThumbColor: readableOn(context.accent),
    inactiveTrackColor: context.ui.line,
    inactiveThumbColor: context.ui.canvas,
    trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    value: value,
    onChanged: onChanged,
  );
}

class TrCheckbox extends StatelessWidget {
  const TrCheckbox(
    this.label, {
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
  }) : assert(tristate || value != null);
  final String label;
  final bool? value;
  final bool tristate;
  final ValueChanged<bool?>? onChanged;
  @override
  Widget build(BuildContext context) => CheckboxListTile(
    title: Text(label, style: const TextStyle(fontSize: 14)),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
    controlAffinity: ListTileControlAffinity.leading,
    checkboxShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(5),
    ),
    activeColor: context.accent,
    checkColor: readableOn(context.accent),
    value: value,
    tristate: tristate,
    onChanged: onChanged,
  );
}

class TrRadioGroup<T extends Object> extends StatelessWidget {
  const TrRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });
  final Map<T, String> options;
  final T? value;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: value,
    onChanged: (next) {
      if (next != null) onChanged?.call(next);
    },
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final option in options.entries)
          RadioListTile<T>(
            title: Text(option.value, style: const TextStyle(fontSize: 14)),
            value: option.key,
            enabled: onChanged != null,
            activeColor: context.accent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          ),
      ],
    ),
  );
}

class TrSlider extends StatelessWidget {
  const TrSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.onChangeEnd,
  }) : assert(min <= value && value <= max),
       assert(divisions == null || divisions > 0);
  final double value, min, max;
  final int? divisions;
  final String? label;
  final ValueChanged<double>? onChanged, onChangeEnd;

  @override
  Widget build(BuildContext context) => Slider(
    value: value,
    min: min,
    max: max,
    divisions: divisions,
    label: label,
    onChanged: onChanged,
    onChangeEnd: onChangeEnd,
    activeColor: context.accent,
    inactiveColor: context.ui.line,
  );
}
