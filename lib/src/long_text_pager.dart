import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'column.dart';
import 'long_text.dart';
import 'navigation.dart';
import 'text.dart';

/// Controls the current page of a [TrLongTextPager].
///
/// The default pagination bar is one way to navigate. Applications can use
/// this controller to build their own controls and observe the measured page
/// count. [pageCount] is zero until the first layout. Create it outside the
/// pager, attach it to only one pager at a time, and dispose it when finished.
class TrLongTextPagerController extends ChangeNotifier {
  TrLongTextPagerController({int initialPage = 1})
    : assert(initialPage >= 1),
      _page = initialPage;

  int _page;
  int _pageCount = 0;
  void Function(int page)? _onPageRequested;

  /// Current one-based page. Before layout, this is the requested page.
  int get page => _page;

  /// Number of measured pages, or zero before the first layout.
  int get pageCount => _pageCount;

  /// Whether this controller is attached to a pager.
  bool get hasClients => _onPageRequested != null;

  /// Requests a page. Requests are clamped to the measured range after layout.
  void jumpToPage(int page) {
    if (page < 1) return;
    final onPageRequested = _onPageRequested;
    if (onPageRequested != null) {
      onPageRequested(page);
    } else if (_page != page) {
      _page = page;
      notifyListeners();
    }
  }

  /// Requests the next page.
  void nextPage() => jumpToPage(_page + 1);

  /// Requests the previous page.
  void previousPage() => jumpToPage(_page - 1);

  void _attach(void Function(int page) onPageRequested) {
    if (_onPageRequested != null) {
      throw StateError(
        'A TrLongTextPagerController can control one pager at a time.',
      );
    }
    _onPageRequested = onPageRequested;
  }

  void _detach() {
    _onPageRequested = null;
    _pageCount = 0;
  }

  void _update({required int page, required int pageCount}) {
    if (_page == page && _pageCount == pageCount) return;
    _page = page;
    _pageCount = pageCount;
    notifyListeners();
  }
}

/// Displays a long document in measured pages with a [TrPagination] control.
///
/// Give this widget bounded width and height, for example as the expanded
/// middle section of a reader between its own header and footer. Page breaks
/// follow [TrLongText]'s paragraph, indentation, font, line-height and spacing
/// rules. Pagination state belongs to this widget unless a controller is
/// supplied.
class TrLongTextPager extends StatefulWidget {
  const TrLongTextPager({
    super.key,
    required this.text,
    this.controller,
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
    this.initialPage = 1,
    this.onPageChanged,
    this.paginationBuilder,
  }) : assert(lineHeight == null || lineHeight > 0),
       assert(paragraphSpacing >= 0),
       assert(indentEm >= 0),
       assert(initialPage >= 1);

  /// The complete source document. Each non-empty line is a paragraph.
  final String text;

  /// Optional controller for page navigation and state observation.
  ///
  /// When omitted, the widget owns an internal controller.
  final TrLongTextPagerController? controller;

  /// Base font size before responsive and accessibility scaling.
  final double? fontSize;

  /// Line-height multiplier applied within each displayed paragraph.
  final double? lineHeight;

  /// Space between paragraphs.
  final double paragraphSpacing;

  /// Whether to normalize and indent paragraph first lines.
  final bool indentParagraphs;

  /// Width of paragraph first-line indentation in effective font sizes.
  final double indentEm;

  /// Optional decoration drawn inside the reserved indentation width.
  final String indentText;

  /// Additional style merged with inherited text style.
  final TextStyle? style;

  /// Optional explicit text color.
  final Color? color;

  /// Background surface used for automatic contrast when it cannot be inferred.
  final Color? background;

  /// Whether to select text color from its background contrast.
  final bool autoContrast;

  /// Text alignment for each paragraph.
  final TextAlign? textAlign;

  /// Page selected on first layout when [controller] is omitted.
  final int initialPage;

  /// Called after the user selects another page.
  final ValueChanged<int>? onPageChanged;

  /// Optional replacement for the standard [TrPagination] controls.
  final Widget Function(
    BuildContext context,
    int page,
    int pageCount,
    ValueChanged<int> onChanged,
  )?
  paginationBuilder;

  @override
  State<TrLongTextPager> createState() => _TrLongTextPagerState();
}

class _TrLongTextPagerState extends State<TrLongTextPager> {
  late TrLongTextPagerController _controller;
  late bool _ownsController;
  Object? _layoutKey;
  List<_TextPage>? _pages;

  @override
  void initState() {
    super.initState();
    _useController(widget.controller);
  }

  void _useController(TrLongTextPagerController? controller) {
    _ownsController = controller == null;
    _controller =
        controller ??
        TrLongTextPagerController(initialPage: widget.initialPage);
    _controller._attach(_requestPage);
  }

  @override
  void didUpdateWidget(covariant TrLongTextPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller._detach();
      if (_ownsController) _controller.dispose();
      _layoutKey = null;
      _pages = null;
      _useController(widget.controller);
    }
  }

  @override
  void dispose() {
    _controller._detach();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _requestPage(int next) {
    final pageCount = _controller.pageCount;
    final page = pageCount > 0 ? next.clamp(1, pageCount) : next;
    if (page == _controller.page) return;
    setState(() => _controller._update(page: page, pageCount: pageCount));
    widget.onPageChanged?.call(page);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      if (bounds.maxHeight < context.trAdaptive.componentSize(72) ||
          bounds.maxWidth < context.trAdaptive.componentSize(96)) {
        return const Align(
          alignment: Alignment.topLeft,
          child: TrText('空间不足，请增加阅读区域或减小字号'),
        );
      }
      return _buildPager(context);
    },
  );

  Widget _buildPager(BuildContext context) => TrColumn(
    spacing: context.trAdaptive.space(8),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) {
            assert(
              constraints.hasBoundedWidth && constraints.hasBoundedHeight,
              'TrLongTextPager needs finite width and height.',
            );
            final pages = _pagesFor(context, constraints);
            final page = _controller.page.clamp(1, pages.length);
            if (page != _controller.page ||
                _controller.pageCount != pages.length) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _controller._update(page: page, pageCount: pages.length);
                }
              });
            }
            final slice = pages[page - 1];
            return _buildSlice(slice);
          },
        ),
      ),
      AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final pageCount = _controller.pageCount;
          final visiblePageCount = pageCount == 0 ? 1 : pageCount;
          final page = _controller.page.clamp(1, visiblePageCount);

          return widget.paginationBuilder?.call(
                context,
                page,
                visiblePageCount,
                _requestPage,
              ) ??
              TrPagination(
                page: page,
                pageCount: visiblePageCount,
                onChanged: _requestPage,
              );
        },
      ),
    ],
  );

  List<_TextPage> _pagesFor(BuildContext context, BoxConstraints constraints) {
    final defaults = DefaultTextStyle.of(context);
    final adaptive = context.trAdaptive;
    final media = MediaQuery.of(context);
    final layoutKey = (
      constraints.maxWidth,
      constraints.maxHeight,
      widget.text,
      widget.fontSize,
      widget.lineHeight,
      widget.paragraphSpacing,
      widget.indentParagraphs,
      widget.indentEm,
      widget.indentText,
      widget.style,
      widget.textAlign,
      defaults.style,
      defaults.maxLines,
      defaults.softWrap,
      defaults.overflow,
      defaults.textAlign,
      defaults.textHeightBehavior,
      defaults.textWidthBasis,
      media.textScaler,
      media.boldText,
      media.lineHeightScaleFactorOverride,
      media.letterSpacingOverride,
      media.wordSpacingOverride,
      Directionality.of(context),
      Localizations.maybeLocaleOf(context),
      adaptive.text,
      adaptive.spacing,
    );
    if (_layoutKey == layoutKey && _pages != null) return _pages!;
    _layoutKey = layoutKey;
    final pages = <_TextPage>[];
    if (widget.text.isEmpty) {
      final empty = [_TextPage(0, 0, false)];
      _pages = empty;
      return empty;
    }
    var start = 0;
    var continuesParagraph = false;
    while (start < widget.text.length) {
      final fit = _LongTextLayout(
        _display(widget.text),
        startOffset: start,
        indentFirstParagraph: !continuesParagraph,
      ).measureFit(context, constraints);
      if (fit.endOffset == start) {
        pages.add(_TextPage(start, start, continuesParagraph));
        break;
      }
      final end = fit.endOffset;
      pages.add(_TextPage(start, end, continuesParagraph));
      if (!fit.hasOverflow) break;
      start = end;
      continuesParagraph = fit.continuesParagraph;
    }
    if (pages.isEmpty) pages.add(const _TextPage(0, 0, false));
    _pages = pages;
    return pages;
  }

  TrLongText _display(String text, {bool? indentParagraphs}) => TrLongText(
    text,
    fontSize: widget.fontSize,
    lineHeight: widget.lineHeight,
    paragraphSpacing: widget.paragraphSpacing,
    indentParagraphs: indentParagraphs ?? widget.indentParagraphs,
    indentEm: widget.indentEm,
    indentText: widget.indentText,
    style: widget.style,
    color: widget.color,
    background: widget.background,
    autoContrast: widget.autoContrast,
    textAlign: widget.textAlign,
  );

  Widget _buildSlice(_TextPage page) {
    final slice = widget.text.substring(page.start, page.end);
    if (slice.isEmpty) {
      return Align(
        alignment: Alignment.topLeft,
        child: TrText(widget.text.isEmpty ? '暂无正文' : '空间不足，请增加阅读区域或减小字号'),
      );
    }
    if (!page.continuesParagraph || !widget.indentParagraphs) {
      return _display(slice);
    }
    final boundary = RegExp(r'\r\n?|\n').firstMatch(slice);
    if (boundary == null) {
      return _display(slice, indentParagraphs: false);
    }
    final firstParagraph = slice.substring(0, boundary.start);
    final followingParagraphs = slice.substring(boundary.end);
    return TrColumn(
      spacing: 0,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TrText(
          firstParagraph,
          style: (widget.style ?? const TextStyle()).copyWith(
            fontSize: widget.fontSize,
            height: widget.lineHeight,
          ),
          color: widget.color,
          background: widget.background,
          autoContrast: widget.autoContrast,
          textAlign: widget.textAlign,
        ),
        if (followingParagraphs.trim().isNotEmpty)
          SizedBox(height: contextSpacing(widget.paragraphSpacing)),
        if (followingParagraphs.trim().isNotEmpty)
          _display(followingParagraphs),
      ],
    );
  }

  double contextSpacing(double value) => context.trAdaptive.space(value);
}

class _LongTextLayout {
  const _LongTextLayout(
    this.display, {
    required this.startOffset,
    required this.indentFirstParagraph,
  });

  final TrLongText display;
  final int startOffset;
  final bool indentFirstParagraph;

  static final _line = RegExp(r'[^\r\n]+');

  Iterable<({int start, int end, int valueStart, String value, bool indent})>
  get _paragraphs sync* {
    var index = 0;
    for (final match in _line.allMatches(display.text, startOffset)) {
      final visibleStart = match.start < startOffset
          ? startOffset
          : match.start;
      final raw = display.text.substring(visibleStart, match.end);
      if (raw.trim().isEmpty) continue;
      final indent =
          display.indentParagraphs && (index > 0 || indentFirstParagraph);
      yield (
        start: match.start,
        end: match.end,
        value: indent ? raw.trimLeft() : raw,
        valueStart:
            visibleStart + (indent ? raw.length - raw.trimLeft().length : 0),
        indent: indent && display.indentEm > 0,
      );
      index++;
    }
  }

  _FitResult measureFit(BuildContext context, BoxConstraints constraints) {
    final defaults = DefaultTextStyle.of(context);
    final paragraphStyle = (display.style ?? const TextStyle()).copyWith(
      fontSize: display.fontSize,
      height: display.lineHeight,
    );
    var effective = trAdaptiveTextStyle(context, paragraphStyle);
    if (MediaQuery.boldTextOf(context)) {
      effective = effective.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final lineHeightOverride = MediaQuery.maybeLineHeightScaleFactorOverrideOf(
      context,
    );
    final letterSpacingOverride = MediaQuery.maybeLetterSpacingOverrideOf(
      context,
    );
    final wordSpacingOverride = MediaQuery.maybeWordSpacingOverrideOf(context);
    if (lineHeightOverride != null ||
        letterSpacingOverride != null ||
        wordSpacingOverride != null) {
      effective = effective.merge(
        TextStyle(
          height: lineHeightOverride,
          letterSpacing: letterSpacingOverride,
          wordSpacing: wordSpacingOverride,
        ),
      );
    }
    final scaler = MediaQuery.textScalerOf(context);
    final width = constraints.maxWidth;
    final gap = context.trAdaptive.space(display.paragraphSpacing);
    final ellipsis =
        (effective.overflow ?? defaults.overflow) == TextOverflow.ellipsis;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textAlign: display.textAlign ?? defaults.textAlign ?? TextAlign.start,
      textScaler: scaler,
      locale: Localizations.maybeLocaleOf(context),
      textHeightBehavior:
          defaults.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
      textWidthBasis: defaults.textWidthBasis,
      maxLines: defaults.maxLines,
      ellipsis: ellipsis ? '\u2026' : null,
    );
    final indent = _indentDimensions(painter, effective, width);
    var usedHeight = 0.0;
    try {
      for (final (index, paragraph) in _paragraphs.indexed) {
        if (index > 0) usedHeight += gap;
        bool fits(String value) {
          painter.text = paragraph.indent
              ? TextSpan(
                  style: effective,
                  children: [
                    const WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: SizedBox.shrink(),
                    ),
                    TextSpan(text: value),
                  ],
                )
              : TextSpan(text: value, style: effective);
          if (paragraph.indent) {
            painter.setPlaceholderDimensions([indent]);
          }
          painter.layout(
            minWidth: width,
            maxWidth: defaults.softWrap || ellipsis ? width : double.infinity,
          );
          return usedHeight + painter.height <= constraints.maxHeight &&
              !painter.didExceedMaxLines &&
              painter.computeLineMetrics().every(
                (line) => line.width <= width + 0.0001,
              );
        }

        final end = _fitParagraph(paragraph.value, fits);
        if (end == paragraph.value.length) {
          usedHeight += painter.height;
          continue;
        }
        if (end == 0 || paragraph.value.substring(0, end).trim().isEmpty) {
          return _FitResult(
            index == 0 ? startOffset : paragraph.start,
            textLength: display.text.length,
          );
        }
        return _FitResult(
          paragraph.valueStart + end,
          textLength: display.text.length,
          continuesParagraph: true,
        );
      }
      return _FitResult(display.text.length, textLength: display.text.length);
    } finally {
      painter.dispose();
    }
  }

  PlaceholderDimensions _indentDimensions(
    TextPainter body,
    TextStyle style,
    double maxWidth,
  ) {
    final size = style.fontSize ?? 14;
    final scale = size == 0 ? 0.0 : body.textScaler.scale(size) / size;
    final width = (size * display.indentEm * scale).clamp(0.0, maxWidth);
    var height = 0.0;
    if (display.indentText.isNotEmpty) {
      final prefix = TextPainter(
        text: TextSpan(text: display.indentText, style: style),
        textDirection: body.textDirection,
        locale: body.locale,
        textHeightBehavior: body.textHeightBehavior,
        maxLines: 1,
      );
      try {
        prefix.layout();
        height = prefix.height * scale;
      } finally {
        prefix.dispose();
      }
    }
    return PlaceholderDimensions(
      size: Size(width, height),
      alignment: PlaceholderAlignment.middle,
    );
  }

  static int _fitParagraph(String value, bool Function(String) fits) {
    const chunk = 128;
    if (value.length <= chunk && fits(value)) return value.length;
    final offsets = [0];
    var low = 0;
    var limit = chunk;
    for (final grapheme in value.characters) {
      final end = offsets.last + grapheme.length;
      offsets.add(end);
      if (value.length > chunk && (end >= limit || end == value.length)) {
        if (!fits(value.substring(0, end))) break;
        if (end == value.length) return end;
        low = offsets.length - 1;
        limit = end * 2;
      }
    }
    var high = offsets.length - 1;
    while (low + 1 < high) {
      final middle = (low + high) ~/ 2;
      if (fits(value.substring(0, offsets[middle]))) {
        low = middle;
      } else {
        high = middle;
      }
    }
    return offsets[low];
  }
}

class _FitResult {
  const _FitResult(
    this.endOffset, {
    required this.textLength,
    this.continuesParagraph = false,
  });

  final int endOffset;
  final int textLength;
  final bool continuesParagraph;

  bool get hasOverflow => endOffset < textLength;
}

class _TextPage {
  const _TextPage(this.start, this.end, this.continuesParagraph);

  final int start;
  final int end;
  final bool continuesParagraph;
}
