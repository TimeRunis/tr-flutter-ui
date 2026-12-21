import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'controls.dart';

class TrPasswordField extends StatefulWidget {
  const TrPasswordField({
    super.key,
    required this.controller,
    required this.onSubmit,
    this.enabled = true,
    this.hint,
    this.newPassword = false,
    this.next = false,
  });
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final String? hint;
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
    decoration: InputDecoration(
      hintText: widget.hint ?? (widget.newPassword ? '新密码' : '密码'),
      prefixIcon: const Icon(LucideIcons.lockKeyhole, size: 18),
      suffixIcon: TrToolButton(
        hidden ? LucideIcons.eye : LucideIcons.eyeOff,
        hidden ? '显示密码' : '隐藏密码',
        () => setState(() => hidden = !hidden),
        size: 17,
      ),
    ),
  );
}
