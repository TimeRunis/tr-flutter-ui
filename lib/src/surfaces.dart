import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';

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
      borderRadius: BorderRadius.circular(16),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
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
  const TrTag(this.label, {super.key, this.icon, this.tone = TrTone.neutral});
  final String label;
  final IconData? icon;
  final TrTone tone;
  @override
  Widget build(BuildContext context) {
    final fill = tone.background(context);
    final ink = readableAccent(tone.ink(context), fill);
    return DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: const StadiumBorder()),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: ink, size: 14),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TrBadge extends StatelessWidget {
  const TrBadge(this.count, {super.key});
  final int count;
  @override
  Widget build(BuildContext context) => count <= 0
      ? const SizedBox.shrink()
      : Container(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          constraints: const BoxConstraints(minWidth: 19, minHeight: 19),
          decoration: ShapeDecoration(
            color: context.accent,
            shape: const StadiumBorder(),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              count > 99 ? '99+' : '$count',
              semanticsLabel: '$count',
              style: TextStyle(
                color: readableOn(context.accent),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
}

class TrNotice extends StatelessWidget {
  const TrNotice(
    this.message, {
    super.key,
    this.tone = TrTone.info,
    this.onClose,
  });
  final String message;
  final TrTone tone;
  final VoidCallback? onClose;
  @override
  Widget build(BuildContext context) {
    final fill = tone.background(context);
    final ink = readableAccent(tone.ink(context), fill);
    return Semantics(
      liveRegion: true,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.only(left: 14, right: 4),
          child: Row(
            children: [
              Icon(tone.icon, color: ink, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 2,
                  ),
                  child: Text(
                    message,
                    style: TextStyle(fontSize: 14, color: ink),
                  ),
                ),
              ),
              if (onClose != null)
                IconButton(
                  tooltip: '关闭',
                  onPressed: onClose,
                  icon: Icon(LucideIcons.x, size: 17, color: ink),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class TrProgress extends StatelessWidget {
  const TrProgress({super.key, this.value, this.label})
    : assert(value == null || (value >= 0 && value <= 1));
  final double? value;
  final String? label;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (label != null) ...[
        Row(
          children: [
            Expanded(child: Text(label!, style: const TextStyle(fontSize: 13))),
            if (value != null)
              Text('${(value! * 100).round()}%', style: context.ui.caption),
          ],
        ),
        const SizedBox(height: 10),
      ],
      LinearProgressIndicator(
        value: value,
        semanticsLabel: label,
        minHeight: 6,
        borderRadius: BorderRadius.circular(10),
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
}) {
  final ui = context.ui;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ui.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 3),
        action: action,
        content: Text(message, style: TextStyle(color: ui.canvas)),
      ),
    );
}
