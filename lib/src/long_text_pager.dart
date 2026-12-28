import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'long_text.dart';
import 'text.dart';

/// Builds the content for a one-based page of a [TrLongTextPager].
///
/// The returned widget measures the bounded area where it is laid out.
/// Wrap it in [Padding] or use [Expanded] between a header and footer.
typedef TrLongTextPageBuilder = Widget Function(BuildContext context, int page);

/// Builds custom paging UI around measured [TrLongTextPager] pages.
///
/// The callback can return a [PageView], a single-page reader, or another
/// presentation. Use `pageBuilder(context, index + 1)` in a [PageView] to
/// preserve the measured line breaks and paragraph continuation behavior.
typedef TrLongTextPagerBuilder = Widget Function(
  BuildContext context,
  int page,
  int pageCount,
  TrLongTextPagerController controller,
  TrLongTextPageBuilder pageBuilder,
);

/// The range of original text displayed on one measured page.
@immutable
class TrLongTextPage {
  const TrLongTextPage._(this.start, this.end, this.continuesParagraph);

  /// Inclusive UTF-16 offset in [TrLongTextPager.text].
  final int start;

  /// Exclusive UTF-16 offset. Use `text.substring(start, end)` for the source.
  final int end;

  /// Whether the first paragraph continues from the preceding page.
  final bool continuesParagraph;
}

/// Owns the current page and exposes the measured ranges of a [TrLongTextPager].
///
/// Create it outside the pager, attach it to only one pager at a time and
/// dispose it when finished. Listen for navigation and new layout results.
class TrLongTextPagerController extends ChangeNotifier {
  TrLongTextPagerController({int initialPage = 1})
    : assert(initialPage >= 1),
      _page = initialPage;

  int _page;
  List<TrLongTextPage> _pages = const [];
  ValueChanged<int>? _onPageChanged;

  /// Current one-based page. Before layout, this is the requested page.
  int get page => _page;

  /// Read-only ranges published after layout. List indices start at zero.
  List<TrLongTextPage> get pages => _pages;

  /// Number of readable pages, or zero when no text fits or before layout.
  int get pageCount => _pages.length;

  /// The range for [page], or null when there are no readable pages.
  TrLongTextPage? get currentPage => isReady ? _pages[_page - 1] : null;

  /// Whether a readable page is available.
  bool get isReady => _pages.isNotEmpty;

  bool get hasPreviousPage => isReady && _page > 1;
  bool get hasNextPage => _page < pageCount;

  /// Whether this controller is attached to a pager.
  bool get hasClients => _onPageChanged != null;

  /// Requests a page. Requests are clamped to the measured range after layout.
  void jumpToPage(int page) {
    if (page < 1) return;
    final next = isReady ? page.clamp(1, pageCount) : page;
    if (next == _page) return;
    _page = next;
    notifyListeners();
    _onPageChanged?.call(next);
  }

  /// Requests the next page.
  void nextPage() => jumpToPage(_page + 1);

  /// Requests the previous page.
  void previousPage() => jumpToPage(_page - 1);

  void _attach(ValueChanged<int> onPageChanged) {
    if (hasClients) {
      throw StateError(
        'A TrLongTextPagerController can control one pager at a time.',
      );
    }
    _onPageChanged = onPageChanged;
  }

  void _detach() {
    _onPageChanged = null;
    _pages = const [];
  }

  void _setPages(List<TrLongTextPage> pages) {
    if (identical(_pages, pages)) return;
    _pages = pages;
    if (isReady && _page > pageCount) {
      jumpToPage(pageCount);
      return;
    }
    notifyListeners();
  }
}

/// Measures a long document into pages and builds the selected page.
///
/// Give this widget bounded width and height, for example as the expanded
/// middle section of a reader between its own header and footer. Page breaks
/// follow [TrLongText]'s paragraph, indentation, font, line-height and spacing
/// rules. The page state is owned by the required [controller]. This widget
/// does not include navigation controls. Use [pagerBuilder] to compose a
/// [PageView] or another paging UI. Omitting [pagerBuilder] displays only the
/// current page.
class TrLongTextPager extends StatefulWidget {
  const TrLongTextPager({
    super.key,
    required this.text,
    required this.controller,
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
    this.onPageChanged,
    this.pagerBuilder,
  }) : assert(lineHeight == null || lineHeight > 0),
       assert(paragraphSpacing >= 0),
       assert(indentEm >= 0);

  /// The complete source document. Each non-empty line is a paragraph.
  final String text;

  /// Externally owned page state and navigation controller.
  ///
  /// The caller creates and disposes the controller. A controller may be
  /// attached to one pager at a time.
  final TrLongTextPagerController controller;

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

  /// Called on navigation and when reflow clamps the selected page.
  final ValueChanged<int>? onPageChanged;

  /// Optional custom presentation for measured page content.
  ///
  /// The page number and `pageBuilder` use one-based numbering. Always lay
  /// out at least one page, even before [TrLongTextPagerController.isReady].
  /// The initial count allows the requested page to be built. The measured
  /// count is published after layout. All pages must give the body the same
  /// bounded size and text settings. When omitted, only the selected page
  /// is displayed.
  final TrLongTextPagerBuilder? pagerBuilder;

  @override
  State<TrLongTextPager> createState() => _TrLongTextPagerState();
}

class _TrLongTextPagerState extends State<TrLongTextPager> {
  Object? _layoutKey;
  List<TrLongTextPage> _pages = const [];

  @override
  void initState() {
    super.initState();
    widget.controller._attach(_onPageChanged);
  }

  @override
  void didUpdateWidget(covariant TrLongTextPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller._detach();
      widget.controller._attach(_onPageChanged);
    }
  }

  @override
  void dispose() {
    widget.controller._detach();
    super.dispose();
  }

  void _onPageChanged(int page) => widget.onPageChanged?.call(page);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final controller = widget.controller;
      final builder = widget.pagerBuilder;
      if (builder == null) return _buildPage(context, controller.page);

      // A lazy PageView needs an item to lay out before the body can report
      // its size. Allow the requested initial page without guessing its fit.
      final page = _layoutKey != null && _pages.isEmpty ? 1 : controller.page;
      final count = controller.isReady ? controller.pageCount : page;
      return builder(context, page, count, controller, _buildPage);
    },
  );

  Widget _buildPage(BuildContext _, int pageNumber) => LayoutBuilder(
    builder: (context, bounds) {
      assert(
        bounds.hasBoundedWidth && bounds.hasBoundedHeight,
        'TrLongTextPager page content needs finite width and height. '
        'Use Expanded when placing the page body in a Column.',
      );
      final controller = widget.controller;
      final pages = _pagesFor(context, bounds, pageNumber);
      if (identical(_pages, pages) && !identical(controller.pages, pages)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted &&
              widget.controller == controller &&
              identical(_pages, pages)) {
            controller._setPages(pages);
          }
        });
      }
      if (pages.isEmpty) {
        return Align(
          alignment: Alignment.topLeft,
          child: TrText(
            widget.text.trim().isEmpty ? '暂无正文' : '空间不足，请增加阅读区域或减小字号',
          ),
        );
      }

      // The previous selection can exceed the new count during reflow,
      // before the controller publishes the updated ranges after this frame.
      final page = pageNumber == controller.page
          ? pageNumber.clamp(1, pages.length)
          : pageNumber;
      if (page < 1 || page > pages.length) {
        return const SizedBox.shrink();
      }
      return _buildSlice(context, pages[page - 1]);
    },
  );

  List<TrLongTextPage> _pagesFor(
    BuildContext context,
    BoxConstraints constraints,
    int pageNumber,
  ) {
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
      defaults.textHeightBehavior ?? DefaultTextHeightBehavior.maybeOf(context),
      defaults.textWidthBasis,
      media.textScaler,
      media.boldText,
      media.lineHeightScaleFactorOverride,
      media.letterSpacingOverride,
      media.wordSpacingOverride,
      Directionality.of(context),
      Localizations.maybeLocaleOf(context),
      adaptive.text,
      adaptive.lineHeight,
      adaptive.letterSpacing,
      adaptive.spacing,
    );
    if (_layoutKey == layoutKey) return _pages;
    final pages = _measurePages(context, constraints);
    // Neighbouring pages may also be laid out during a swipe. A temporary
    // constraint on one of them must not replace the active page's layout.
    if (_layoutKey == null ||
        pageNumber == widget.controller.page ||
        !widget.controller.isReady) {
      _layoutKey = layoutKey;
      _pages = pages;
    }
    return pages;
  }

  List<TrLongTextPage> _measurePages(
    BuildContext context,
    BoxConstraints constraints,
  ) {
    if (constraints.biggest.isEmpty || widget.text.trim().isEmpty) {
      return const [];
    }
    final pages = <TrLongTextPage>[];
    final display = _display(widget.text);
    var start = 0;
    var continuesParagraph = false;
    while (start < widget.text.length) {
      final fit = _LongTextLayout(
        display,
        startOffset: start,
        indentFirstParagraph: !continuesParagraph,
      ).measureFit(context, constraints);
      if (fit.endOffset == start) return const [];
      final end = fit.endOffset;
      pages.add(TrLongTextPage._(start, end, continuesParagraph));
      if (!fit.hasOverflow) break;
      start = end;
      continuesParagraph = fit.continuesParagraph;
    }
    return List.unmodifiable(pages);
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

  Widget _buildSlice(BuildContext context, TrLongTextPage page) {
    final slice = widget.text.substring(page.start, page.end);
    if (!page.continuesParagraph || !widget.indentParagraphs) {
      return _display(slice);
    }
    final boundary = RegExp(r'\r\n?|\n').firstMatch(slice);
    if (boundary == null) {
      return _display(slice, indentParagraphs: false);
    }
    final firstParagraph = slice.substring(0, boundary.start);
    final followingParagraphs = slice.substring(boundary.end);
    return Column(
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
          SizedBox(height: context.trAdaptive.space(widget.paragraphSpacing)),
        if (followingParagraphs.trim().isNotEmpty)
          _display(followingParagraphs),
      ],
    );
  }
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
