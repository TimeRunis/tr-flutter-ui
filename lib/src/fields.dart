import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'controls.dart';
import 'row.dart';
import 'theme.dart';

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
  }) : assert(controller == null || initialValue == null),
       assert(maxLines > 0);

  final String? hint, label, error, initialValue;
  final IconData? icon;
  final Widget? suffix;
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
    style: TextStyle(
      fontSize: 15,
      color: enabled ? context.ui.ink : context.ui.muted,
    ),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: error,
      prefixIcon: icon == null ? null : Icon(icon, size: 18),
      suffixIcon: suffix,
    ),
  );
}

/// The clear affordance follows programmatic edits as well as typed input.
class TrSearchField extends StatelessWidget {
  const TrSearchField({
    super.key,
    required this.controller,
    this.hint = '搜索',
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.trailing,
  });

  final TextEditingController controller;
  final String hint;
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
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(LucideIcons.search, size: 17),
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 38,
          minHeight: 44,
        ),
        suffixIconConstraints: const BoxConstraints(maxHeight: 44),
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
  });

  final Map<T, String> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final enabled = onChanged != null && options.isNotEmpty;
      final fieldWidth = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : 240.0;
      final itemWidth = (fieldWidth - 16).clamp(112.0, 520.0).toDouble();
      final ui = context.ui;
      final shape = RoundedRectangleBorder(
        side: BorderSide(color: ui.line),
        borderRadius: BorderRadius.circular(16),
      );
      return SizedBox(
        width: constraints.maxWidth.isFinite ? fieldWidth : null,
        child: MenuAnchor(
          animated: true,
          alignmentOffset: const Offset(0, 4),
          style: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(ui.canvas),
            shadowColor: const WidgetStatePropertyAll(Colors.black26),
            elevation: const WidgetStatePropertyAll(4),
            padding: const WidgetStatePropertyAll(EdgeInsets.all(4)),
            shape: WidgetStatePropertyAll(shape),
          ),
          menuChildren: [
            for (final entry in options.entries)
              Padding(
                padding: const EdgeInsets.all(4),
                child: MenuItemButton(
                  clipBehavior: Clip.antiAlias,
                  onPressed: enabled ? () => onChanged!(entry.key) : null,
                  style: ButtonStyle(
                    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                    minimumSize: WidgetStatePropertyAll(Size(itemWidth, 44)),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  child: SizedBox(
                    width: itemWidth,
                    child: TrRow(
                      title: Text(
                        entry.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      minHeight: 44,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      borderRadius: BorderRadius.circular(10),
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
              borderRadius: BorderRadius.circular(13),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 13,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        value == null ? hint : options[value] ?? hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          color: enabled ? ui.ink : ui.muted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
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
  }) : assert(optionsMaxHeight > 0);
  final AutocompleteOptionsBuilder<T> optionsBuilder;
  final ValueChanged<T> onSelected;
  final String Function(T)? displayStringForOption;
  final String? hint, initialValue;
  final double optionsMaxHeight;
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
    fieldViewBuilder: (_, controller, node, submit) => TrInput(
      controller: controller,
      focusNode: node,
      hint: hint,
      icon: LucideIcons.search,
      onSubmitted: (_) => submit(),
    ),
  );
}
