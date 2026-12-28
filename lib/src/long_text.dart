import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'column.dart';
import 'text.dart';

/// Displays plain text as paragraphs with optional first-line indentation.
///
/// Each non-empty line in [text] is treated as one paragraph. Empty lines are
/// ignored, and [paragraphSpacing] controls the gap between visible paragraphs.
/// When indentation is enabled, existing leading whitespace is normalized and
/// each paragraph reserves [indentEm] font sizes before its first line. When
/// disabled, source indentation is kept.
/// [lineHeight] can adjust spacing between wrapped lines, while
/// [paragraphSpacing] controls the gap between separate paragraphs.
/// Whitespace inside each paragraph remains unchanged.
class TrLongText extends StatelessWidget {
  const TrLongText(
    this.text, {
    super.key,
    this.fontSize,
    this.lineHeight,
    this.paragraphSpacing = 12,
    this.indentParagraphs = true,
    this.indentEm = 2,
    this.indentText = '',
    this.style,
    this.color,
    this.background,
    this.autoContrast = true,
    this.textAlign,
  }) : assert(lineHeight == null || lineHeight > 0),
       assert(indentEm >= 0);

  /// Plain text. Newline-separated non-empty lines become paragraphs.
  final String text;

  /// Optional font size before responsive scaling.
  ///
  /// When omitted, the surrounding text style supplies the font size.
  final double? fontSize;

  /// Line-height multiplier applied to paragraphs in this component.
  ///
  /// For example, `1.7` sets the line height to about 1.7 times the effective
  /// font size. When omitted, [style]'s height or the inherited text metrics
  /// are used.
  final double? lineHeight;

  /// Gap between paragraphs before responsive spacing is applied.
  final double paragraphSpacing;

  /// Whether to normalize and indent each paragraph.
  final bool indentParagraphs;

  /// Width of the first-line indentation, measured in effective font sizes.
  ///
  /// The default is two font sizes and follows responsive and system text
  /// scaling.
  final double indentEm;

  /// Optional text drawn at the start of the reserved [indentEm] width.
  ///
  /// This text does not determine the indentation width and is clipped if it
  /// is wider than the reserved area. An empty string leaves the area blank.
  final String indentText;

  /// Additional text styling, merged with the surrounding text style.
  final TextStyle? style;

  /// Explicit text color. When omitted, [autoContrast] follows [TrText].
  final Color? color;

  /// Background used for automatic contrast when the painted surface cannot
  /// be inferred from an ancestor.
  final Color? background;

  /// Whether to select a contrasting color for each paragraph.
  final bool autoContrast;

  /// Alignment shared by all paragraphs.
  final TextAlign? textAlign;

  TextStyle get _paragraphStyle => (style ?? const TextStyle()).copyWith(
    fontSize: fontSize,
    height: lineHeight,
  );

  static final _line = RegExp(r'[^\r\n]+');

  Iterable<({String value, bool indent})> get _paragraphs sync* {
    for (final match in _line.allMatches(text)) {
      final raw = match[0]!;
      if (raw.trim().isEmpty) continue;
      final indent = indentParagraphs;
      yield (
        value: indent ? raw.trimLeft() : raw,
        indent: indent && indentEm > 0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final paragraphs = _paragraphs.toList(growable: false);
    if (paragraphs.isEmpty) return const SizedBox.shrink();

    final paragraphStyle = _paragraphStyle;
    return TrColumn(
      spacing: 0,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, paragraph) in paragraphs.indexed) ...[
          if (index > 0)
            SizedBox(
              key: ValueKey('tr-long-text-gap-$index'),
              height: context.trAdaptive.space(paragraphSpacing),
            ),
          TrText(
            paragraph.value,
            style: paragraphStyle,
            color: color,
            background: background,
            autoContrast: autoContrast,
            firstLineIndentEm: paragraph.indent ? indentEm : null,
            firstLineIndentText: indentText,
            textAlign: textAlign,
          ),
        ],
      ],
    );
  }
}
