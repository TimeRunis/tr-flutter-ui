import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';

import 'theme.dart';
import 'text.dart';

class TrSwitch extends StatelessWidget {
  const TrSwitch(
    this.label, {
    super.key,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.labelWidget,
    this.subtitleWidget,
  });
  final String label;
  final String? subtitle;
  final Widget? labelWidget, subtitleWidget;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context)
        .copyWith(visualDensity: context.trAdaptive.visualDensity),
    child: SwitchListTile(
      title:
          labelWidget ??
          TrText(
            label,
            style: const TextStyle(fontSize: 14),
            color: onChanged == null ? context.ui.muted : context.ui.ink,
            autoContrast: false,
          ),
      subtitle:
          subtitleWidget ??
          (subtitle == null
              ? null
              : TrText(subtitle!, style: context.ui.caption)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          context.trAdaptive.componentSize(12),
        ),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: context.trAdaptive.space(12),
      ),
      activeTrackColor: context.accent,
      activeThumbColor: readableOn(context.accent),
      inactiveTrackColor: context.ui.line,
      inactiveThumbColor: context.ui.canvas,
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      value: value,
      onChanged: onChanged,
    ),
  );
}

class TrCheckbox extends StatelessWidget {
  const TrCheckbox(
    this.label, {
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.labelWidget,
  }) : assert(tristate || value != null);
  final String label;
  final bool? value;
  final bool tristate;
  final ValueChanged<bool?>? onChanged;
  final Widget? labelWidget;
  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context)
        .copyWith(visualDensity: context.trAdaptive.visualDensity),
    child: CheckboxListTile(
      title:
          labelWidget ??
          TrText(
            label,
            style: const TextStyle(fontSize: 14),
            color: onChanged == null ? context.ui.muted : context.ui.ink,
            autoContrast: false,
          ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          context.trAdaptive.componentSize(12),
        ),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: context.trAdaptive.space(8),
      ),
      controlAffinity: ListTileControlAffinity.leading,
      checkboxShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          context.trAdaptive.componentSize(5),
        ),
      ),
      activeColor: context.accent,
      checkColor: readableOn(context.accent),
      value: value,
      tristate: tristate,
      onChanged: onChanged,
    ),
  );
}

class TrRadioGroup<T extends Object> extends StatelessWidget {
  const TrRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.labelBuilder,
  });
  final Map<T, String> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final Widget Function(T value, String label)? labelBuilder;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context)
        .copyWith(visualDensity: context.trAdaptive.visualDensity),
    child: RadioGroup<T>(
      groupValue: value,
      onChanged: (next) {
        if (next != null) onChanged?.call(next);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 0,
        children: [
          for (final option in options.entries)
            RadioListTile<T>(
              title:
                  labelBuilder?.call(option.key, option.value) ??
                  TrText(
                    option.value,
                    style: const TextStyle(fontSize: 14),
                    color: onChanged == null
                        ? context.ui.muted
                        : context.ui.ink,
                    autoContrast: false,
                  ),
              value: option.key,
              enabled: onChanged != null,
              activeColor: context.accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  context.trAdaptive.componentSize(12),
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: context.trAdaptive.space(8),
              ),
            ),
        ],
      ),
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
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context)
        .copyWith(visualDensity: context.trAdaptive.visualDensity),
    child: Slider(
      value: value,
      min: min,
      max: max,
      divisions: divisions,
      label: label,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
      activeColor: context.accent,
      inactiveColor: context.ui.line,
    ),
  );
}
