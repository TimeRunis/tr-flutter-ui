import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'column.dart';
import 'text.dart';

/// Displays plain text as paragraphs with optional first-line indentation.
///
/// Each non-empty line in [text] is treated as one paragraph. Empty lines are
/// ignored, and [paragraphSpacing] controls the gap between visible paragraphs.
/// When indentation is enabled, existing leading whitespace is normalized to
/// [indentText]. When disabled, source indentation is kept.
/// Whitespace inside each paragraph remains unchanged.
class TrLongText extends StatelessWidget {
  const TrLongText(
    this.text, {
    super.key,
    this.fontSize,
    this.paragraphSpacing = 12,
    this.indentParagraphs = true,
    this.indentText = '\u3000\u3000',
    this.style,
    this.color,
    this.background,
    this.autoContrast = true,
    this.textAlign,
  });

  /// Plain text. Newline-separated non-empty lines become paragraphs.
  final String text;

  /// Optional font size before responsive scaling.
  ///
  /// When omitted, the surrounding text style supplies the font size.
  final double? fontSize;

  /// Gap between paragraphs before responsive spacing is applied.
  final double paragraphSpacing;

  /// Whether to normalize and indent each paragraph using [indentText].
  final bool indentParagraphs;

  /// Text prepended to each paragraph when [indentParagraphs] is true.
  ///
  /// The default is two full-width spaces. Provide a string that renders
  /// reliably with the fonts available on the target devices, such as ASCII
  /// spaces or a visible marker. An empty string removes the indentation.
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

  @override
  Widget build(BuildContext context) {
    final paragraphs = text
        .split(RegExp(r'\r\n?|\n'))
        .where((paragraph) => paragraph.trim().isNotEmpty)
        .toList(growable: false);
    if (paragraphs.isEmpty) return const SizedBox.shrink();

    final paragraphStyle = (style ?? const TextStyle()).copyWith(
      fontSize: fontSize,
    );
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
            indentParagraphs ? '$indentText${paragraph.trimLeft()}' : paragraph,
            style: paragraphStyle,
            color: color,
            background: background,
            autoContrast: autoContrast,
            textAlign: textAlign,
          ),
        ],
      ],
    );
  }
}
