import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'display.dart';
import 'theme.dart';

import 'controls.dart';

class TrPasswordField extends StatefulWidget {
  const TrPasswordField({
    super.key,
    required this.controller,
    required this.onSubmit,
    this.enabled = true,
    this.hint,
    this.hintWidget,
    this.newPassword = false,
    this.next = false,
  });
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final String? hint;
  final Widget? hintWidget;
  final bool enabled, newPassword, next;
  @override
  State<TrPasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<TrPasswordField> {
  bool hidden = true;
  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.controller,
    enabled: widget.enabled,
    obscureText: hidden,
    textInputAction: widget.next ? TextInputAction.next : TextInputAction.done,
    onSubmitted: widget.next ? null : (_) => widget.onSubmit(),
    autofillHints: [
      widget.newPassword ? AutofillHints.newPassword : AutofillHints.password,
    ],
    enableSuggestions: false,
    autocorrect: false,
    style: trAdaptiveTextStyle(context, const TextStyle(fontSize: 15)),
    decoration: InputDecoration(
      hint: widget.hintWidget,
      hintText: widget.hintWidget == null
          ? widget.hint ?? (widget.newPassword ? '新密码' : '密码')
          : null,
      hintStyle: trAdaptiveTextStyle(
        context,
        TextStyle(color: context.ui.muted, fontSize: 14),
      ),
      prefixIcon: const TrIcon(LucideIcons.lockKeyhole, size: 18),
      suffixIcon: TrToolButton(
        hidden ? LucideIcons.eye : LucideIcons.eyeOff,
        hidden ? '显示密码' : '隐藏密码',
        () => setState(() => hidden = !hidden),
        size: 17,
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: context.trAdaptive.space(15),
        vertical: context.trAdaptive.space(15),
      ),
    ),
  );
}
