import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'theme.dart';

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
    final inherited = DefaultTextStyle.of(context).style;
    final effectiveStyle = inherited.merge(style);
    final fontSize = effectiveStyle.fontSize;
    final responsiveStyle = fontSize == null
        ? effectiveStyle
        : effectiveStyle.copyWith(fontSize: context.trAdaptive.text * fontSize);
    final indentEm = firstLineIndentEm;
    final textStyle = ink == null
        ? responsiveStyle
        : responsiveStyle.copyWith(color: ink);
    if (indentEm != null && indentEm > 0) {
      final direction = textDirection ?? Directionality.of(context);
      final scaler = textScaler ?? MediaQuery.textScalerOf(context);
      final effectiveFontSize = scaler.scale(responsiveStyle.fontSize ?? 14);
      return Text.rich(
        TextSpan(
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: SizedBox(
                width: effectiveFontSize * indentEm,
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
                          textScaler: textScaler,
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
