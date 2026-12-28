import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Returns an ink color that stands out on [background].
///
/// Selects the better-contrasting of [Colors.white] and the framework's dark
/// ink color using the WCAG relative-luminance contrast formula.
Color readableOn(Color background) {
  const darkInk = Color(0xff202020);
  final luminance = background.computeLuminance();
  double ratio(Color foreground) {
    final foregroundLuminance = foreground.computeLuminance();
    final lighter = math.max(luminance, foregroundLuminance);
    final darker = math.min(luminance, foregroundLuminance);
    return (lighter + .05) / (darker + .05);
  }

  return ratio(Colors.white) > ratio(darkInk) ? Colors.white : darkInk;
}

// Keep the chosen color for fills. On light or dark surfaces, adjust only
// the foreground tone until labels retain a readable contrast.
Color readableAccent(Color color, Color surface) {
  final background = surface.computeLuminance();
  final target = readableOn(surface);
  for (int i = 0; i <= 20; i++) {
    final candidate = Color.lerp(color, target, i / 20)!;
    final l = candidate.computeLuminance();
    final contrast = (l + .05) / (background + .05);
    if (contrast >= 4.5 || contrast <= 1 / 4.5) return candidate;
  }
  return target;
}

class TrPalette extends ThemeExtension<TrPalette> {
  final bool dark;
  final Color? background;
  const TrPalette(this.dark, [this.background]);

  @override
  TrPalette copyWith({bool? dark, Color? background}) =>
      TrPalette(dark ?? this.dark, background ?? this.background);
  @override
  TrPalette lerp(TrPalette? other, double t) =>
      other == null || t < .5 ? this : other;

  Color get canvas =>
      background ?? (dark ? const Color(0xff1b1b1b) : Colors.white);
  Color _shade(double t) => Color.lerp(canvas, ink, t)!;
  Color get panel => background != null
      ? Color.lerp(canvas, dark ? Colors.black : Colors.white, .14)!
      : dark
      ? const Color(0xff141414)
      : const Color(0xfff7f7f7);
  Color get soft => background != null
      ? _shade(.065)
      : dark
      ? const Color(0xff2b2b2b)
      : const Color(0xfff1f1f1);
  Color get selected => background != null
      ? _shade(.12)
      : dark
      ? const Color(0xff343434)
      : const Color(0xffe9e9e9);
  Color get ink => background != null
      ? readableOn(canvas)
      : dark
      ? const Color(0xfff3f3f3)
      : const Color(0xff202020);
  Color get muted => background != null
      ? readableAccent(_shade(.57), canvas)
      : dark
      ? const Color(0xffaaaaaa)
      : const Color(0xff686868);
  Color get line => background != null
      ? _shade(.16)
      : dark
      ? const Color(0xff393939)
      : const Color(0xffe4e4e4);
  Color _status(Color color) =>
      background == null ? color : readableAccent(color, canvas);
  Color get success =>
      _status(dark ? const Color(0xff69d3a1) : const Color(0xff188456));
  Color get danger =>
      _status(dark ? const Color(0xffff9188) : const Color(0xffbd3737));
  TextStyle get body => TextStyle(fontSize: 15, color: ink, height: 1.5);
  TextStyle get label => TextStyle(fontSize: 14, color: ink);
  TextStyle get caption => TextStyle(fontSize: 12, color: muted, height: 1.4);
  TextStyle get title =>
      TextStyle(fontSize: 17, color: ink, fontWeight: FontWeight.w600);
  TextStyle get heading => TextStyle(
    fontSize: 26,
    color: ink,
    fontWeight: FontWeight.w600,
    letterSpacing: -.8,
  );

  ThemeData get theme {
    final brightness = dark ? Brightness.dark : Brightness.light;
    final colors = ColorScheme.fromSeed(seedColor: ink, brightness: brightness)
        .copyWith(
          primary: ink,
          onPrimary: canvas,
          surface: canvas,
          onSurface: ink,
          onSurfaceVariant: muted,
          secondary: ink,
          outline: line,
          error: danger,
          surfaceTint: Colors.transparent,
          surfaceContainerLowest: canvas,
          surfaceContainerLow: panel,
          surfaceContainerHigh: soft,
          surfaceContainerHighest: soft,
          surfaceContainer: panel,
        );
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
      borderSide: BorderSide(color: color),
      borderRadius: BorderRadius.circular(13),
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: colors,
      extensions: [this],
      canvasColor: canvas,
      cardColor: canvas,
      scaffoldBackgroundColor: canvas,
      fontFamilyFallback: const [
        'Microsoft YaHei UI',
        'PingFang SC',
        'Noto Sans CJK SC',
      ],
      // FilledButton defaults to labelLarge. Overriding its textStyle in
      // filledButtonTheme would replace the text theme's font family and
      // fallbacks with an unrelated TextStyle.
      textTheme: const TextTheme(
        labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      dividerColor: line,
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      hoverColor: ink.withValues(alpha: .045),
      splashFactory: NoSplash.splashFactory,
      inputDecorationTheme: InputDecorationThemeData(
        isDense: true,
        filled: true,
        fillColor: canvas,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
        border: outline(line),
        enabledBorder: outline(line),
        focusedBorder: outline(muted),
        hintStyle: TextStyle(color: muted, fontSize: 14),
        prefixIconColor: muted,
        suffixIconColor: muted,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 46)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: canvas,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: canvas,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: line),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        actionTextColor: canvas,
        disabledActionTextColor: canvas.withValues(alpha: .38),
      ),
    );
  }
}

extension TrColorsOf on BuildContext {
  TrPalette get ui =>
      Theme.of(this).extension<TrPalette>() ??
      TrPalette(Theme.of(this).brightness == Brightness.dark);
  Color get accent => Theme.of(this).colorScheme.primary;
  Color get highlight => accent == ui.ink
      ? (ui.dark ? const Color(0xff64b1ff) : const Color(0xff006cde))
      : accent;
  Color get selectionTint => accent == ui.ink
      ? ui.selected
      : Color.alphaBlend(
          accent.withValues(alpha: ui.dark ? .21 : .12),
          ui.canvas,
        );
}

/// Builds a theme with readable text while preserving the requested button fill.
ThemeData trTheme({bool dark = false, Color? background, Color? primary}) {
  final ui = TrPalette(
    background == null ? dark : readableOn(background) == Colors.white,
    background,
  );
  final base = ui.theme;
  if (primary == null) return base;
  final fill = primary;
  final onFill = readableOn(fill);
  final accent = readableAccent(fill, ui.canvas);
  final soft = Color.alphaBlend(
    accent.withValues(alpha: ui.dark ? .21 : .12),
    ui.canvas,
  );
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: accent,
      onPrimary: readableOn(accent),
      secondary: accent,
      onSecondary: readableOn(accent),
      secondaryContainer: soft,
      onSecondaryContainer: accent,
      primaryContainer: soft,
      onPrimaryContainer: accent,
    ),
    hoverColor: accent.withValues(alpha: .08),
    focusColor: accent.withValues(alpha: .12),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionHandleColor: accent,
      selectionColor: accent.withValues(alpha: .26),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: accent,
      textColor: readableOn(accent),
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: accent, width: 1.4),
        borderRadius: BorderRadius.circular(13),
      ),
      prefixIconColor: accent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: base.filledButtonTheme.style?.merge(
        FilledButton.styleFrom(backgroundColor: fill, foregroundColor: onFill),
      ),
    ),
  );
}
