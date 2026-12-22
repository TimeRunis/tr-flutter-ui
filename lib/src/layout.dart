import 'package:material_ui/material_ui.dart';

import 'column.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'motion.dart';
import 'row.dart';
import 'surfaces.dart';
import 'theme.dart';
import 'display.dart';
import 'text.dart';

/// Fluid columns with natural-height children, for bounded widths.
class TrGrid extends StatelessWidget {
  const TrGrid({
    super.key,
    required this.children,
    this.minWidth = 200,
    this.gap = 16,
    this.maxColumns = 4,
  }) : assert(minWidth > 0 && gap >= 0 && maxColumns > 0);
  final List<Widget> children;
  final double minWidth, gap;
  final int maxColumns;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final n = ((box.maxWidth + gap) / (minWidth + gap)).floor().clamp(
        1,
        maxColumns,
      );
      final width = (box.maxWidth - gap * (n - 1)) / n;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

class TrDivider extends StatelessWidget {
  const TrDivider({
    super.key,
    this.label,
    this.labelWidget,
    this.spacing = 16,
    this.horizontalInset = 16,
  }) : assert(spacing >= 0 && horizontalInset >= 0);
  final String? label;
  final Widget? labelWidget;
  final double spacing, horizontalInset;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: horizontalInset),
    child: TrColumn(
      mainAxisSize: MainAxisSize.min,
      spacing: 0,
      children: [
        SizedBox(height: spacing),
        if (label == null && labelWidget == null)
          const Divider(height: 1, thickness: 1)
        else
          Row(
            spacing: 14,
            children: [
              const Expanded(child: Divider(height: 1, thickness: 1)),
              Flexible(
                child: DefaultTextStyle.merge(
                  style: context.ui.caption,
                  textAlign: TextAlign.center,
                  child:
                      labelWidget ??
                      TrText(label!, textAlign: TextAlign.center),
                ),
              ),
              const Expanded(child: Divider(height: 1, thickness: 1)),
            ],
          ),
        SizedBox(height: spacing),
      ],
    ),
  );
}

class TrAccordion extends StatelessWidget {
  const TrAccordion({
    super.key,
    required this.title,
    required this.child,
    required this.expanded,
    required this.onChanged,
    this.titleWidget,
  });
  final String title;
  final Widget? titleWidget;
  final bool expanded;
  final Widget child;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => TrCard(
    padding: EdgeInsets.zero,
    child: TrColumn(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 0,
      children: [
        Semantics(
          expanded: expanded,
          child: TrRow(
            title: DefaultTextStyle.merge(
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: onChanged == null ? context.ui.muted : context.ui.ink,
              ),
              child: titleWidget ?? TrText(title, autoContrast: false),
            ),
            trailing: AnimatedRotation(
              turns: expanded ? .5 : 0,
              duration: context.feedbackTime,
              child: const TrIcon(LucideIcons.chevronDown, size: 17),
            ),
            enabled: onChanged != null,
            onTap: onChanged == null ? null : () => onChanged!(!expanded),
            padding: const EdgeInsets.all(16),
            minHeight: 52,
            borderRadius: expanded
                ? const BorderRadius.vertical(top: Radius.circular(16))
                : BorderRadius.circular(16),
            backgroundColor: Colors.transparent,
            borderColor: Colors.transparent,
          ),
        ),
        AnimatedSize(
          duration: context.feedbackTime,
          alignment: Alignment.topCenter,
          child: Visibility(
            visible: expanded,
            maintainState: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: child,
            ),
          ),
        ),
      ],
    ),
  );
}

class TrSkeleton extends StatelessWidget {
  const TrSkeleton({super.key, this.width, this.height = 14, this.radius = 8})
    : assert(height > 0 && radius >= 0);
  final double? width;
  final double height, radius;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.ui.soft,
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}

class TrTimeline extends StatelessWidget {
  const TrTimeline({super.key, required this.children, this.current});
  final List<Widget> children;
  final int? current;
  @override
  Widget build(BuildContext context) => TrColumn(
    mainAxisSize: MainAxisSize.min,
    spacing: 0,
    children: [
      for (final (i, item) in children.indexed)
        Stack(
          children: [
            if (i != children.length - 1)
              PositionedDirectional(
                start: 5,
                top: 12,
                bottom: -6,
                child: Container(width: 1, color: context.ui.line),
              ),
            PositionedDirectional(
              start: 0,
              top: 5,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: i == current ? context.accent : context.ui.line,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: 26,
                bottom: i == children.length - 1 ? 0 : 20,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Semantics(selected: i == current, child: item),
              ),
            ),
          ],
        ),
    ],
  );
}
