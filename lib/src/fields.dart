import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'adaptive.dart';
import 'controls.dart';
import 'row.dart';
import 'theme.dart';
import 'display.dart';
import 'text.dart';

/// A themed form field. [controller] and [initialValue] are mutually exclusive.
class TrInput extends StatelessWidget {
  const TrInput({
    super.key,
    this.hint,
    this.label,
    this.icon,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.error,
    this.enabled = true,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.suffix,
    this.labelWidget,
    this.hintWidget,
    this.errorWidget,
  }) : assert(controller == null || initialValue == null),
       assert(maxLines > 0);

  final String? hint, label, error, initialValue;
  final IconData? icon;
  final Widget? suffix;
  final Widget? labelWidget, hintWidget, errorWidget;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged, onSubmitted;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    initialValue: initialValue,
    focusNode: focusNode,
    onChanged: onChanged,
    onFieldSubmitted: onSubmitted,
    validator: validator,
    enabled: enabled,
    maxLines: maxLines,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    autofillHints: autofillHints,
    style: trAdaptiveTextStyle(
      context,
      TextStyle(
        fontSize: 15,
        color: enabled ? context.ui.ink : context.ui.muted,
      ),
    ),
    decoration: InputDecoration(
      label: labelWidget,
      labelText: labelWidget == null ? label : null,
      hint: hintWidget,
      hintText: hintWidget == null ? hint : null,
      hintStyle: trAdaptiveTextStyle(
        context,
        TextStyle(color: context.ui.muted, fontSize: 14),
      ),
      labelStyle: trAdaptiveTextStyle(
        context,
        TextStyle(color: context.ui.muted, fontSize: 12),
      ),
      floatingLabelStyle: trAdaptiveTextStyle(
        context,
        TextStyle(color: context.ui.muted, fontSize: 12),
      ),
      errorStyle: trAdaptiveTextStyle(context, const TextStyle(fontSize: 12)),
      error: errorWidget,
      errorText: errorWidget == null ? error : null,
      prefixIcon: icon == null ? null : TrIcon(icon, size: 18),
      suffixIcon: suffix,
      contentPadding: EdgeInsets.symmetric(
        horizontal: context.trAdaptive.space(15),
        vertical: context.trAdaptive.space(15),
      ),
    ),
  );
}

/// A themed multi-line form field intended for longer text.
///
/// The controller and initial value are mutually exclusive. The default
/// visible height is five lines, with additional text scrolling in the field.
class TrLongTextField extends StatelessWidget {
  const TrLongTextField({
    super.key,
    this.hint,
    this.label,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.error,
    this.enabled = true,
    this.minLines = 5,
    this.maxLines = 8,
    this.keyboardType = TextInputType.multiline,
    this.textInputAction = TextInputAction.newline,
    this.labelWidget,
    this.hintWidget,
    this.errorWidget,
  }) : assert(controller == null || initialValue == null),
       assert(minLines > 0),
       assert(maxLines == null || maxLines >= minLines);

  final String? hint, label, error, initialValue;
  final Widget? labelWidget, hintWidget, errorWidget;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged, onSubmitted;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final int minLines;
  final int? maxLines;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    initialValue: initialValue,
    focusNode: focusNode,
    onChanged: onChanged,
    onFieldSubmitted: onSubmitted,
    validator: validator,
    enabled: enabled,
    minLines: minLines,
    maxLines: maxLines,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    textAlignVertical: TextAlignVertical.top,
    style: trAdaptiveTextStyle(
      context,
      TextStyle(
        fontSize: 15,
        color: enabled ? context.ui.ink : context.ui.muted,
      ),
    ),
    decoration: InputDecoration(
      alignLabelWithHint: true,
      label: labelWidget,
      labelText: labelWidget == null ? label : null,
      hint: hintWidget,
      hintText: hintWidget == null ? hint : null,
      hintStyle: trAdaptiveTextStyle(
        context,
        TextStyle(color: context.ui.muted, fontSize: 14),
      ),
      labelStyle: trAdaptiveTextStyle(
        context,
        TextStyle(color: context.ui.muted, fontSize: 12),
      ),
      floatingLabelStyle: trAdaptiveTextStyle(
        context,
        TextStyle(color: context.ui.muted, fontSize: 12),
      ),
      errorStyle: trAdaptiveTextStyle(context, const TextStyle(fontSize: 12)),
      error: errorWidget,
      errorText: errorWidget == null ? error : null,
      contentPadding: EdgeInsets.all(context.trAdaptive.space(15)),
    ),
  );
}

/// The clear affordance follows programmatic edits as well as typed input.
class TrSearchField extends StatelessWidget {
  const TrSearchField({
    super.key,
    required this.controller,
    this.hint = '搜索',
    this.hintWidget,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.trailing,
  });

  final TextEditingController controller;
  final String hint;
  final Widget? hintWidget;
  final ValueChanged<String>? onChanged, onSubmitted;
  final FocusNode? focusNode;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, value, _) => TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: trAdaptiveTextStyle(context, const TextStyle(fontSize: 14)),
      decoration: InputDecoration(
        hint: hintWidget,
        hintText: hintWidget == null ? hint : null,
        hintStyle: trAdaptiveTextStyle(
          context,
          TextStyle(color: context.ui.muted, fontSize: 14),
        ),
        prefixIcon: const TrIcon(LucideIcons.search, size: 17),
        contentPadding: EdgeInsets.symmetric(
          vertical: context.trAdaptive.space(10),
        ),
        prefixIconConstraints: BoxConstraints(
          minWidth: context.trAdaptive.componentSize(38),
          minHeight: context.trAdaptive.componentSize(44),
        ),
        suffixIconConstraints: BoxConstraints(
          maxHeight: context.trAdaptive.componentSize(44),
        ),
        suffixIcon: value.text.isEmpty
            ? trailing
            : TrToolButton(LucideIcons.x, '清空搜索', () {
                controller.clear();
                onChanged?.call('');
              }, size: 16),
      ),
    ),
  );
}

/// A controlled dropdown. Keys are values and labels are displayed verbatim.
class TrSelect<T extends Object> extends StatelessWidget {
  const TrSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.hint = '请选择',
    this.optionBuilder,
    this.hintWidget,
  });

  final Map<T, String> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String hint;
  final Widget Function(T value, String label)? optionBuilder;
  final Widget? hintWidget;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final adaptive = context.trAdaptive;
      final enabled = onChanged != null && options.isNotEmpty;
      final fieldWidth = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : 240.0;
      final itemWidth = (fieldWidth - adaptive.space(16))
          .clamp(adaptive.componentSize(112), adaptive.componentSize(520))
          .toDouble();
      final ui = context.ui;
      final shape = RoundedRectangleBorder(
        side: BorderSide(color: ui.line),
        borderRadius: BorderRadius.circular(adaptive.componentSize(16)),
      );
      return SizedBox(
        width: constraints.maxWidth.isFinite ? fieldWidth : null,
        child: MenuAnchor(
          animated: true,
          alignmentOffset: Offset(0, adaptive.space(4)),
          style: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(ui.canvas),
            shadowColor: const WidgetStatePropertyAll(Colors.black26),
            elevation: const WidgetStatePropertyAll(4),
            padding: WidgetStatePropertyAll(EdgeInsets.all(adaptive.space(4))),
            shape: WidgetStatePropertyAll(shape),
          ),
          menuChildren: [
            for (final entry in options.entries)
              Padding(
                padding: EdgeInsets.all(adaptive.space(4)),
                child: MenuItemButton(
                  clipBehavior: Clip.antiAlias,
                  onPressed: enabled ? () => onChanged!(entry.key) : null,
                  style: ButtonStyle(
                    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                    minimumSize: WidgetStatePropertyAll(
                      Size(itemWidth, adaptive.componentSize(44)),
                    ),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          adaptive.componentSize(10),
                        ),
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: itemWidth,
                    child: TrRow(
                      title:
                          optionBuilder?.call(entry.key, entry.value) ??
                          TrText(
                            entry.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            autoContrast: false,
                          ),
                      minHeight: 44,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      borderRadius: BorderRadius.circular(
                        adaptive.componentSize(10),
                      ),
                      backgroundColor: value == entry.key
                          ? context.selectionTint
                          : Colors.transparent,
                    ),
                  ),
                ),
              ),
          ],
          builder: (context, controller, child) => InputDecorator(
            isEmpty: value == null,
            isFocused: controller.isOpen,
            decoration: InputDecoration(
              enabled: enabled,
              contentPadding: EdgeInsets.zero,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(adaptive.componentSize(13)),
              onTap: enabled
                  ? () {
                      if (controller.isOpen) {
                        controller.close();
                      } else {
                        controller.open();
                      }
                    }
                  : null,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: adaptive.space(15),
                  vertical: adaptive.space(13),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: value == null && hintWidget != null
                          ? DefaultTextStyle.merge(
                              style: trAdaptiveTextStyle(
                                context,
                                TextStyle(
                                  fontSize: 15,
                                  color: enabled ? ui.ink : ui.muted,
                                ),
                              ),
                              child: hintWidget!,
                            )
                          : value != null &&
                                options.containsKey(value) &&
                                optionBuilder != null
                          ? optionBuilder!(value!, options[value]!)
                          : TrText(
                              value == null ? hint : options[value] ?? hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                color: enabled ? ui.ink : ui.muted,
                              ),
                              autoContrast: false,
                            ),
                    ),
                    SizedBox(width: adaptive.space(8)),
                    TrIcon(
                      controller.isOpen
                          ? LucideIcons.chevronUp
                          : LucideIcons.chevronDown,
                      size: 17,
                      color: ui.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Typed autocomplete with keyboard navigation and a themed input field.
class TrAutocomplete<T extends Object> extends StatelessWidget {
  const TrAutocomplete({
    super.key,
    required this.optionsBuilder,
    required this.onSelected,
    this.displayStringForOption,
    this.hint,
    this.initialValue,
    this.optionsMaxHeight = 240,
    this.optionsViewBuilder,
    this.fieldViewBuilder,
  }) : assert(optionsMaxHeight > 0);
  final AutocompleteOptionsBuilder<T> optionsBuilder;
  final ValueChanged<T> onSelected;
  final String Function(T)? displayStringForOption;
  final String? hint, initialValue;
  final double optionsMaxHeight;
  final AutocompleteOptionsViewBuilder<T>? optionsViewBuilder;
  final AutocompleteFieldViewBuilder? fieldViewBuilder;
  @override
  Widget build(BuildContext context) => Autocomplete<T>(
    initialValue: initialValue == null
        ? null
        : TextEditingValue(text: initialValue!),
    optionsBuilder: optionsBuilder,
    onSelected: onSelected,
    optionsMaxHeight: optionsMaxHeight,
    displayStringForOption:
        displayStringForOption ?? (option) => option.toString(),
    optionsViewBuilder: optionsViewBuilder,
    fieldViewBuilder:
        fieldViewBuilder ??
        (_, controller, node, submit) => TrInput(
          controller: controller,
          focusNode: node,
          hint: hint,
          icon: LucideIcons.search,
          onSubmitted: (_) => submit(),
        ),
  );
}
