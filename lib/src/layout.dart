import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'motion.dart';
import 'surfaces.dart';
import 'theme.dart';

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
    this.spacing = 16,
    this.horizontalInset = 16,
  }) : assert(spacing >= 0 && horizontalInset >= 0);
  final String? label;
  final double spacing, horizontalInset;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: horizontalInset),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: spacing),
        if (label == null)
          const Divider(height: 1, thickness: 1)
        else
          Row(
            spacing: 14,
            children: [
              const Expanded(child: Divider(height: 1, thickness: 1)),
              Flexible(
                child: Text(
                  label!,
                  style: context.ui.caption,
                  textAlign: TextAlign.center,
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
  });
  final String title;
  final bool expanded;
  final Widget child;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => TrCard(
    padding: EdgeInsets.zero,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: expanded,
          button: true,
          child: InkWell(
            onTap: onChanged == null ? null : () => onChanged!(!expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: onChanged == null
                            ? context.ui.muted
                            : context.ui.ink,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? .5 : 0,
                    duration: context.feedbackTime,
                    child: const Icon(LucideIcons.chevronDown, size: 17),
                  ),
                ],
              ),
            ),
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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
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
