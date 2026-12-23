import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'column.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'controls.dart';
import 'theme.dart';
import 'display.dart';
import 'text.dart';

class TrCard extends StatelessWidget {
  const TrCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? context.selectionTint : context.ui.canvas,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: selected ? context.accent : context.ui.line),
      borderRadius: BorderRadius.circular(context.trAdaptive.componentSize(16)),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding * context.trAdaptive.spacing,
        child: child,
      ),
    ),
  );
}

enum TrTone { neutral, info, success, danger }

extension on TrTone {
  Color ink(BuildContext context) => switch (this) {
    TrTone.neutral => context.ui.ink,
    TrTone.info => context.highlight,
    TrTone.success => context.ui.success,
    TrTone.danger => context.ui.danger,
  };
  IconData get icon => switch (this) {
    TrTone.neutral || TrTone.info => LucideIcons.info,
    TrTone.success => LucideIcons.circleCheck,
    TrTone.danger => LucideIcons.circleAlert,
  };
  Color background(BuildContext context) => this == TrTone.neutral
      ? context.ui.soft
      : Color.alphaBlend(
          ink(context).withValues(alpha: context.ui.dark ? .16 : .085),
          context.ui.canvas,
        );
}

class TrTag extends StatelessWidget {
  const TrTag(
    this.label, {
    super.key,
    this.icon,
    this.tone = TrTone.neutral,
    this.labelWidget,
  });
  final String label;
  final IconData? icon;
  final TrTone tone;
  final Widget? labelWidget;
  @override
  Widget build(BuildContext context) {
    final fill = tone.background(context);
    final ink = readableAccent(tone.ink(context), fill);
    return DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: const StadiumBorder()),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.trAdaptive.space(11),
          vertical: context.trAdaptive.space(5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              TrIcon(icon, color: ink, size: 14),
              SizedBox(width: context.trAdaptive.space(5)),
            ],
            Flexible(
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                child: labelWidget ?? TrText(label, autoContrast: false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TrBadge extends StatelessWidget {
  const TrBadge(
    this.count, {
    super.key,
    this.child,
    this.badgeWidget,
    this.offset = Offset.zero,
    this.maxCount = 99,
    this.backgroundColor,
  }) : assert(maxCount > 0);
  final int count;
  final Widget? child, badgeWidget;
  final Offset offset;
  final int maxCount;
  final Color? backgroundColor;
  @override
  Widget build(BuildContext context) {
    final fill = backgroundColor ?? context.accent;
    final badge = count <= 0
        ? null
        : Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.trAdaptive.space(5),
            ),
            constraints: BoxConstraints(
              minWidth: context.trAdaptive.componentSize(19),
              minHeight: context.trAdaptive.componentSize(19),
            ),
            decoration: ShapeDecoration(
              color: fill,
              shape: const StadiumBorder(),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: readableOn(fill),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                child: badgeWidget == null
                    ? TrText(
                        count > maxCount ? '$maxCount+' : '$count',
                        semanticsLabel: '$count',
                        autoContrast: false,
                      )
                    : Semantics(label: '$count', child: badgeWidget),
              ),
            ),
          );
    if (child == null) return badge ?? const SizedBox.shrink();
    if (badge == null) return child!;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child!,
        Positioned(top: offset.dy, right: -offset.dx, child: badge),
      ],
    );
  }
}

class TrNotice extends StatelessWidget {
  const TrNotice(
    this.message, {
    super.key,
    this.tone = TrTone.info,
    this.onClose,
    this.messageWidget,
  });
  final String message;
  final TrTone tone;
  final VoidCallback? onClose;
  final Widget? messageWidget;
  @override
  Widget build(BuildContext context) {
    final fill = tone.background(context);
    final ink = readableAccent(tone.ink(context), fill);
    return Semantics(
      liveRegion: true,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(
          context.trAdaptive.componentSize(12),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: context.trAdaptive.space(14),
            right: context.trAdaptive.space(4),
          ),
          child: Row(
            children: [
              TrIcon(tone.icon, color: ink, size: 18),
              SizedBox(width: context.trAdaptive.space(10)),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: context.trAdaptive.space(14),
                    horizontal: context.trAdaptive.space(2),
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(fontSize: 14, color: ink),
                    child: messageWidget ?? TrText(message),
                  ),
                ),
              ),
              if (onClose != null)
                TrToolButton(
                  LucideIcons.x,
                  '关闭',
                  onClose,
                  size: 17,
                  foregroundColor: ink,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class TrProgress extends StatelessWidget {
  const TrProgress({super.key, this.value, this.label, this.labelWidget})
    : assert(value == null || (value >= 0 && value <= 1));
  final double? value;
  final String? label;
  final Widget? labelWidget;
  @override
  Widget build(BuildContext context) => TrColumn(
    mainAxisSize: MainAxisSize.min,
    spacing: 0,
    children: [
      if (label != null || labelWidget != null) ...[
        Row(
          children: [
            Expanded(
              child: DefaultTextStyle.merge(
                style: const TextStyle(fontSize: 13),
                child: labelWidget ?? TrText(label!),
              ),
            ),
            if (value != null)
              TrText('${(value! * 100).round()}%', style: context.ui.caption),
          ],
        ),
        SizedBox(height: context.trAdaptive.space(10)),
      ],
      LinearProgressIndicator(
        value: value,
        semanticsLabel: labelWidget == null ? label : null,
        minHeight: context.trAdaptive.componentSize(6),
        borderRadius: BorderRadius.circular(
          context.trAdaptive.componentSize(10),
        ),
        color: context.accent,
        backgroundColor: context.ui.line,
      ),
    ],
  );
}

void showTrToast(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  Widget? messageWidget,
}) {
  final ui = context.ui;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ui.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            context.trAdaptive.componentSize(14),
          ),
        ),
        duration: const Duration(seconds: 3),
        action: action,
        content: DefaultTextStyle.merge(
          style: TextStyle(color: ui.canvas),
          child: messageWidget ?? TrText(message),
        ),
      ),
    );
}
