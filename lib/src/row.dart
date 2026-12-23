import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'column.dart';

import 'theme.dart';

/// A padded, single-row container with consistent title, subtitle and adornments.
///
/// Use [leading] and [trailing] for optional content at either end. The row
/// supplies its own spacing, minimum height, themed surface, tap target and
/// selected state so repeated information rows line up consistently.
class TrRow extends StatelessWidget {
  const TrRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.selected = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.spacing = 12,
    this.minHeight = 64,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.backgroundColor,
    this.borderColor,
  }) : assert(spacing >= 0),
       assert(minHeight >= 0);

  /// The primary content. Any widget can be used as the title.
  final Widget title;

  /// Secondary content shown below the title.
  final Widget? subtitle;

  /// Optional content aligned to the start of the row.
  final Widget? leading;

  /// Optional content aligned to the end of the row.
  final Widget? trailing;

  /// When supplied, the row gets a full-surface material tap target.
  final VoidCallback? onTap;

  final bool enabled;
  final bool selected;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final double minHeight;
  final BorderRadiusGeometry borderRadius;

  /// Overrides the default panel surface and selected tint.
  final Color? backgroundColor;

  /// Optional outline. Selected rows use the theme accent when omitted.
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final adaptive = context.trAdaptive;
    final ui = context.ui;
    final foreground = enabled ? ui.ink : ui.muted;
    final surface =
        backgroundColor ?? (selected ? context.selectionTint : ui.panel);
    final outline =
        borderColor ??
        (selected ? context.accent.withValues(alpha: .38) : Colors.transparent);

    return Semantics(
      button: onTap != null,
      enabled: enabled && onTap != null,
      selected: selected,
      child: Material(
        color: surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: outline),
          borderRadius: borderRadius * adaptive.component,
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: adaptive.componentSize(minHeight),
          ),
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: padding * adaptive.spacing,
              child: Row(
                spacing: adaptive.space(spacing),
                children: [
                  if (leading != null)
                    IconTheme.merge(
                      data: IconThemeData(
                        color: enabled ? context.accent : ui.muted,
                      ),
                      child: leading!,
                    ),
                  Expanded(
                    child: TrColumn(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 0,
                      children: [
                        DefaultTextStyle.merge(
                          style: TextStyle(
                            color: foreground,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: title,
                          ),
                        ),
                        if (subtitle != null) ...[
                          SizedBox(height: adaptive.space(4)),
                          DefaultTextStyle.merge(
                            style: TextStyle(
                              color: ui.muted,
                              fontSize: 13,
                              height: 1.35,
                            ),
                            child: subtitle!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null)
                    IconTheme.merge(
                      data: IconThemeData(color: ui.muted),
                      child: trailing!,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
