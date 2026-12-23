import 'package:material_ui/material_ui.dart';

/// The three kinds of dimensions adjusted by the responsive scale.
///
/// The values are based on the logical width of the current Flutter view.
/// Components can be tuned independently with [TrAdaptiveScope].
@immutable
class TrAdaptiveScale {
  const TrAdaptiveScale({
    required this.component,
    required this.spacing,
    required this.text,
  });

  /// Uses the package defaults for a logical viewport width.
  factory TrAdaptiveScale.forWidth(double width) {
    if (!width.isFinite || width <= 0) {
      return const TrAdaptiveScale(component: 1, spacing: 1, text: 1);
    }

    double interpolate(double start, double end, double from, double to) {
      final t = ((width - from) / (to - from)).clamp(0.0, 1.0);
      return start + (end - start) * t;
    }

    // Keep the common phone and tablet widths at the package's baseline. The
    // compact transition is limited to very narrow phone views so existing
    // desktop/tablet layouts keep their established logical dimensions.
    final narrow = width < 420;
    return TrAdaptiveScale(
      component: narrow
          ? interpolate(.82, 1, 360, 420)
          : interpolate(1, 1.12, 1280, 1920),
      spacing: narrow
          ? interpolate(.8, 1, 360, 420)
          : interpolate(1, 1.1, 1280, 1920),
      text: narrow
          ? interpolate(.94, 1, 360, 420)
          : interpolate(1, 1.05, 1280, 1920),
    );
  }

  /// Scale used for control dimensions, icons, radii and minimum sizes.
  final double component;

  /// Scale used for padding, gaps and other whitespace.
  final double spacing;

  /// Scale used together with Flutter's accessibility text scaler.
  final double text;

  double componentSize(double value) => value * component;
  double space(double value) => value * spacing;

  /// Scales a control while retaining a 44 logical-pixel interaction target.
  double touchTarget(double value) {
    final scaled = componentSize(value);
    return scaled < 44 ? 44 : scaled;
  }

  /// Density adjustment for Material controls that expose built-in geometry.
  VisualDensity get visualDensity => VisualDensity(
    horizontal: component > 1 ? (component - 1) * 4 : 0,
    vertical: component > 1 ? (component - 1) * 4 : 0,
  );
}

/// Overrides responsive sizing for a subtree.
///
/// A null scale follows the default width-based value. A non-null scale fixes
/// that category to the supplied multiplier. For example, pass `1` to retain
/// the package's original logical dimensions for a category.
class TrAdaptiveScope extends InheritedWidget {
  const TrAdaptiveScope({
    super.key,
    this.componentScale,
    this.spacingScale,
    this.textScale,
    required super.child,
  }) : assert(componentScale == null || componentScale > 0),
       assert(spacingScale == null || spacingScale > 0),
       assert(textScale == null || textScale > 0);

  final double? componentScale;
  final double? spacingScale;
  final double? textScale;

  static TrAdaptiveScale of(BuildContext context) {
    final width = MediaQuery.maybeSizeOf(context)?.width ?? 1280;
    final automatic = TrAdaptiveScale.forWidth(width);
    final scope = context.dependOnInheritedWidgetOfExactType<TrAdaptiveScope>();
    return TrAdaptiveScale(
      component: scope?.componentScale ?? automatic.component,
      spacing: scope?.spacingScale ?? automatic.spacing,
      text: scope?.textScale ?? automatic.text,
    );
  }

  @override
  bool updateShouldNotify(TrAdaptiveScope oldWidget) =>
      componentScale != oldWidget.componentScale ||
      spacingScale != oldWidget.spacingScale ||
      textScale != oldWidget.textScale;
}

extension TrAdaptiveContext on BuildContext {
  /// Current responsive dimensions, automatically derived from view width.
  TrAdaptiveScale get trAdaptive => TrAdaptiveScope.of(this);
}

/// Builds a text style using the inherited style and responsive font size.
///
/// The system text scaler is still applied by [Text] and remains available for
/// accessibility. Use this helper when a custom widget needs framework text
/// sizing while preserving inherited weight, color and other attributes.
TextStyle trAdaptiveTextStyle(BuildContext context, [TextStyle? style]) {
  final inherited = DefaultTextStyle.of(context).style;
  final effective = inherited.merge(style);
  final size = effective.fontSize;
  if (size == null) return effective;
  return effective.copyWith(fontSize: context.trAdaptive.text * size);
}
