import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';

/// A padded vertical content container with a shared gap between children.
class TrColumn extends StatelessWidget {
  const TrColumn({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.textDirection,
    this.verticalDirection = VerticalDirection.down,
    this.textBaseline,
    this.spacing = 12,
  }) : assert(spacing >= 0);

  final List<Widget> children;

  /// Insets the contents. Values are responsive by default.
  final EdgeInsetsGeometry padding;

  /// Separates this container from its surroundings. Values are responsive.
  final EdgeInsetsGeometry margin;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final CrossAxisAlignment crossAxisAlignment;
  final TextDirection? textDirection;
  final VerticalDirection verticalDirection;
  final TextBaseline? textBaseline;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final adaptive = context.trAdaptive;
    return Padding(
      padding: margin * adaptive.spacing,
      child: Padding(
        padding: padding * adaptive.spacing,
        child: Column(
          mainAxisAlignment: mainAxisAlignment,
          mainAxisSize: mainAxisSize,
          crossAxisAlignment: crossAxisAlignment,
          textDirection: textDirection,
          verticalDirection: verticalDirection,
          textBaseline: textBaseline,
          spacing: adaptive.space(spacing),
          children: children,
        ),
      ),
    );
  }
}
