import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'theme.dart';
import 'text.dart';

/// Shared hit area, spacing and hover shape for menus and settings lists.
class TrMenuRow extends StatelessWidget {
  const TrMenuRow(
    this.title, {
    super.key,
    this.leading,
    this.trailing,
    this.subtitle,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
    this.titleWidget,
  });

  final String title;
  final Widget? titleWidget;
  final Widget? leading, trailing, subtitle;
  final VoidCallback? onTap;
  final bool enabled, destructive;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final adaptive = context.trAdaptive;
    return ListTile(
      enabled: enabled,
      dense: true,
      minTileHeight: adaptive.touchTarget(subtitle == null ? 48 : 60),
      contentPadding: EdgeInsets.symmetric(horizontal: adaptive.space(16)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(adaptive.componentSize(12)),
      ),
      textColor: destructive ? ui.danger : ui.ink,
      iconColor: destructive
          ? ui.danger
          : context.accent == ui.ink
          ? ui.muted
          : context.accent,
      leading: leading,
      title:
          titleWidget ??
          TrText(
            title,
            style: const TextStyle(fontSize: 14),
            autoContrast: false,
          ),
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
