import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'theme.dart';

/// Framework typography roles available to [TrText].
///
/// The heading presets h1 through h6 use 32, 26, 22, 20, 17 and 15 logical
/// pixels before scaling. They control typography only.
enum TrTextVariant {
  body,
  label,
  caption,
  title,
  heading,
  h1,
  h2,
  h3,
  h4,
  h5,
  h6,
}

/// Text whose color contrasts with the surface behind it.
///
/// If neither [color] nor [style]'s color or foreground paint is set, the ink
/// is picked by [readableOn] for [background]. Without [background], the
/// closest solid ancestor surface ([Material], [ColoredBox], [DecoratedBox] or
/// [Ink]) is used. Gradients, images, custom painting and sibling layers (for
/// example a background inside a [Stack]) need an explicit [background].
///
/// Ancestor colors are read when this widget builds, so rebuild it when an
/// independently animated background changes, or pass that background in.
class TrText extends StatelessWidget {
  const TrText(
    this.text, {
    super.key,
    this.style,
    this.variant,
    this.bold,
    this.color,
    this.background,
    this.autoContrast = true,
    this.firstLineIndentEm,
    this.firstLineIndentText = '',
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textScaler,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : assert(firstLineIndentEm == null || firstLineIndentEm >= 0);

  final String text;
  final TextStyle? style;

  /// Optional framework typography role. [style] can customize that role.
  /// When omitted, the inherited text style is used.
  final TrTextVariant? variant;

  /// Overrides the weight from [style], [variant] or the inherited style.
  ///
  /// True selects [FontWeight.bold], false selects [FontWeight.normal], and
  /// null (the default) keeps the resolved weight.
  final bool? bold;
  final Color? color;
  final Color? background;
  final bool autoContrast;

  /// Width reserved before the first line, measured in effective font sizes.
  ///
  /// This uses a layout width instead of whitespace glyph metrics, so it is
  /// consistent across fonts and platforms. [firstLineIndentText] is drawn
  /// inside the reserved width.
  final double? firstLineIndentEm;

  /// Optional text drawn at the start of [firstLineIndentEm].
  ///
  /// The text does not determine the reserved width and is clipped if it is
  /// wider than that area.
  final String firstLineIndentText;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final TextScaler? textScaler;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  @override
  Widget build(BuildContext context) {
    final Color? ink;
    if (color != null) {
      ink = color;
    } else if (style?.foreground != null) {
      ink = null;
    } else if (style?.color != null) {
      ink = style?.color;
    } else if (autoContrast) {
      ink = readableOn(
        background ?? _backgroundOf(context) ?? context.ui.canvas,
      );
    } else {
      ink = null;
    }
    final palette = context.ui;
    final baseStyle = switch (variant) {
      TrTextVariant.body => TextStyle(
        fontSize: palette.body.fontSize,
        height: palette.body.height,
      ),
      TrTextVariant.label => TextStyle(fontSize: palette.label.fontSize),
      TrTextVariant.caption => TextStyle(
        fontSize: palette.caption.fontSize,
        height: palette.caption.height,
      ),
      TrTextVariant.h1 => const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: -.8,
      ),
      TrTextVariant.heading || TrTextVariant.h2 => TextStyle(
        fontSize: palette.heading.fontSize,
        fontWeight: palette.heading.fontWeight,
        letterSpacing: palette.heading.letterSpacing,
      ),
      TrTextVariant.h3 => const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
      TrTextVariant.h4 => const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      TrTextVariant.title || TrTextVariant.h5 => TextStyle(
        fontSize: palette.title.fontSize,
        fontWeight: palette.title.fontWeight,
      ),
      TrTextVariant.h6 => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      null => null,
    };
    final responsiveStyle = trAdaptiveTextStyle(
      context,
      baseStyle?.merge(style) ?? style,
    );
    final indentEm = firstLineIndentEm;
    final textStyle = responsiveStyle.copyWith(
      color: ink,
      fontWeight: switch (bold) {
        true => FontWeight.bold,
        false => FontWeight.normal,
        null => null,
      },
    );
    if (indentEm != null && indentEm > 0) {
      final direction = textDirection ?? Directionality.of(context);
      // Flutter scales the entire WidgetSpan, including its child and width.
      final baseFontSize = responsiveStyle.fontSize ?? 14;
      return Text.rich(
        TextSpan(
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: SizedBox(
                width: baseFontSize * indentEm,
                child: firstLineIndentText.isEmpty
                    ? null
                    : Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          firstLineIndentText,
                          style: textStyle,
                          textDirection: direction,
                          locale: locale,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.clip,
                          textScaler: TextScaler.noScaling,
                        ),
                      ),
              ),
            ),
            TextSpan(text: text),
          ],
        ),
        style: textStyle,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textDirection: direction,
        locale: locale,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
        textScaler: textScaler,
        semanticsLabel: semanticsLabel,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
        selectionColor: selectionColor,
      );
    }
    return Text(
      text,
      style: textStyle,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textScaler: textScaler,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}

Color? _backgroundOf(BuildContext context) {
  Color? background;
  context.visitAncestorElements((element) {
    final color = _paintedBackground(element);
    if (color == null || color.a == 0) return true;
    background = background == null
        ? color
        : Color.alphaBlend(background!, color);
    return background!.a < 1;
  });
  return background;
}

Color? _paintedBackground(Element element) {
  final widget = element.widget;
  if (widget is ColoredBox) return widget.color;
  if (widget is DecoratedBox) {
    return widget.position == DecorationPosition.background
        ? _solidColor(widget.decoration)
        : null;
  }
  if (widget is Ink) return _solidColor(widget.decoration);
  if (widget is PhysicalModel) return widget.color;
  if (widget is PhysicalShape) return widget.color;
  if (widget is Material) {
    if (widget.type == MaterialType.transparency) return null;
    return widget.color ??
        switch (widget.type) {
          MaterialType.canvas => Theme.of(element).canvasColor,
          MaterialType.card => Theme.of(element).cardColor,
          MaterialType.button || MaterialType.circle => null,
          MaterialType.transparency => null,
        };
  }
  return null;
}

Color? _solidColor(Decoration? decoration) {
  if (decoration is BoxDecoration) {
    if (decoration.gradient != null || decoration.image != null) return null;
    return decoration.color;
  }
  if (decoration is ShapeDecoration) {
    if (decoration.gradient != null || decoration.image != null) return null;
    return decoration.color;
  }
  return null;
}
