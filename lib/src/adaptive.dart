import 'package:material_ui/material_ui.dart';

/// Dimension multipliers adjusted by the responsive scale.
///
/// The values are based on the logical width of the current Flutter view.
/// Components can be tuned independently with [TrAdaptiveScope].
@immutable
class TrAdaptiveScale {
  const TrAdaptiveScale({
    required this.component,
    required this.spacing,
    required this.text,
    double? icon,
    this.lineHeight = 1,
    double? letterSpacing,
  }) : icon = icon ?? component,
       letterSpacing = letterSpacing ?? text;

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
      icon: narrow
          ? interpolate(.82, 1, 360, 420)
          : interpolate(1, 1.12, 1280, 1920),
      letterSpacing: narrow
          ? interpolate(.94, 1, 360, 420)
          : interpolate(1, 1.05, 1280, 1920),
    );
  }

  /// Scale used for control dimensions, icons, radii and minimum sizes.
  final double component;

  /// Scale used for icon glyph dimensions. It follows [component] by default.
  final double icon;

  /// Scale used for padding, gaps and other whitespace.
  final double spacing;

  /// Scale used together with Flutter's accessibility text scaler.
  final double text;

  /// Scale used for explicit text line-height multipliers.
  final double lineHeight;

  /// Scale used for letter and word spacing in text styles.
  final double letterSpacing;

  double componentSize(double value) => value * component;
  double iconSize(double value) => value * icon;
  double space(double value) => value * spacing;
  double fontSize(double value) => value * text;
  double lineHeightValue(double value) => value * lineHeight;

  /// Scales a control while retaining a 44 logical-pixel interaction target.
  double touchTarget(double value) {
    final scaled = componentSize(value);
    return scaled < 44 ? 44 : scaled;
  }

  /// Density adjustment for Material controls that expose built-in geometry.
  VisualDensity get visualDensity {
    final density = ((component - 1) * 4).clamp(-2.0, 4.0);
    return VisualDensity(horizontal: density, vertical: density);
  }
}

/// Overrides responsive sizing for a subtree.
///
/// A null scale follows the default width-based value. A non-null scale fixes
/// that category to the supplied multiplier. For example, pass `1` to retain
/// the package's original logical dimensions for a category.
class TrAdaptiveScope extends InheritedWidget {
  const TrAdaptiveScope({
    super.key,
    this.enabled = true,
    this.componentScale,
    this.iconScale,
    this.spacingScale,
    this.textScale,
    this.lineHeightScale,
    this.letterSpacingScale,
    required super.child,
  }) : assert(componentScale == null || componentScale > 0),
       assert(iconScale == null || iconScale > 0),
       assert(spacingScale == null || spacingScale > 0),
       assert(textScale == null || textScale > 0),
       assert(lineHeightScale == null || lineHeightScale > 0),
       assert(letterSpacingScale == null || letterSpacingScale > 0);

  /// Disables width-based and configured scaling in this subtree.
  final bool enabled;
  final double? componentScale;
  final double? iconScale;
  final double? spacingScale;
  final double? textScale;
  final double? lineHeightScale;
  final double? letterSpacingScale;

  static TrAdaptiveScale of(BuildContext context) {
    final width = MediaQuery.maybeSizeOf(context)?.width ?? 1280;
    final automatic = TrAdaptiveScale.forWidth(width);
    final scope = context.dependOnInheritedWidgetOfExactType<TrAdaptiveScope>();
    if (scope?.enabled == false) {
      return const TrAdaptiveScale(component: 1, spacing: 1, text: 1);
    }
    final component = scope?.componentScale ?? automatic.component;
    final text = scope?.textScale ?? automatic.text;
    return TrAdaptiveScale(
      component: component,
      icon: scope?.iconScale ?? scope?.componentScale ?? automatic.icon,
      spacing: scope?.spacingScale ?? automatic.spacing,
      text: text,
      lineHeight: scope?.lineHeightScale ?? automatic.lineHeight,
      letterSpacing: scope?.letterSpacingScale ?? text,
    );
  }

  @override
  bool updateShouldNotify(TrAdaptiveScope oldWidget) =>
      enabled != oldWidget.enabled ||
      componentScale != oldWidget.componentScale ||
      iconScale != oldWidget.iconScale ||
      spacingScale != oldWidget.spacingScale ||
      textScale != oldWidget.textScale ||
      lineHeightScale != oldWidget.lineHeightScale ||
      letterSpacingScale != oldWidget.letterSpacingScale;
}

extension TrAdaptiveContext on BuildContext {
  /// Current responsive dimensions, automatically derived from view width.
  TrAdaptiveScale get trAdaptive => TrAdaptiveScope.of(this);
}

/// Builds a text style using the inherited style and responsive text metrics.
///
/// The system text scaler is still applied by [Text] and remains available for
/// accessibility. Use this helper when a custom widget needs framework text
/// sizing while preserving inherited weight, color and other attributes.
TextStyle trAdaptiveTextStyle(BuildContext context, [TextStyle? style]) {
  final inherited = DefaultTextStyle.of(context).style;
  final effective = inherited.merge(style);
  final adaptive = context.trAdaptive;
  return effective.copyWith(
    fontSize: effective.fontSize == null
        ? null
        : adaptive.fontSize(effective.fontSize!),
    letterSpacing: effective.letterSpacing == null
        ? null
        : effective.letterSpacing! * adaptive.letterSpacing,
    wordSpacing: effective.wordSpacing == null
        ? null
        : effective.wordSpacing! * adaptive.letterSpacing,
    height: effective.height == null && adaptive.lineHeight == 1
        ? null
        : adaptive.lineHeightValue(effective.height ?? 1.2),
  );
}

/// Builds a responsive copy of a Material typography theme.
///
/// Use this for native Flutter text controls inside a custom widget. Keep
/// [TrText] outside the scaled theme subtree to avoid applying the same scale
/// twice.
TextTheme trAdaptiveTextTheme(BuildContext context, TextTheme textTheme) {
  TextStyle? adapt(TextStyle? style) =>
      style == null ? null : trAdaptiveTextStyle(context, style);

  return textTheme.copyWith(
    displayLarge: adapt(textTheme.displayLarge),
    displayMedium: adapt(textTheme.displayMedium),
    displaySmall: adapt(textTheme.displaySmall),
    headlineLarge: adapt(textTheme.headlineLarge),
    headlineMedium: adapt(textTheme.headlineMedium),
    headlineSmall: adapt(textTheme.headlineSmall),
    titleLarge: adapt(textTheme.titleLarge),
    titleMedium: adapt(textTheme.titleMedium),
    titleSmall: adapt(textTheme.titleSmall),
    bodyLarge: adapt(textTheme.bodyLarge),
    bodyMedium: adapt(textTheme.bodyMedium),
    bodySmall: adapt(textTheme.bodySmall),
    labelLarge: adapt(textTheme.labelLarge),
    labelMedium: adapt(textTheme.labelMedium),
    labelSmall: adapt(textTheme.labelSmall),
  );
}
