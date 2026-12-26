import 'package:flutter/rendering.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'controls.dart';
import 'motion.dart';
import 'surfaces.dart';
import 'theme.dart';
import 'text.dart';

/// How [TrMasonry] animates when its width or column count changes.
enum TrMasonryAnimation {
  /// Lay out immediately without an animation.
  none,

  /// Briefly fade the grid in when the column count changes. This is the
  /// default: it uses one opacity layer and does not wrap individual items.
  fade,

  /// Slide every built item from its previous position to its new position.
  /// This wraps each built item in a lightweight render proxy.
  reflow,
}

/// A lazy masonry grid that can load more items as the user nears the end.
///
/// Items keep their natural height and are placed in the shortest column. The
/// parent must give this widget a bounded height, for example with [Expanded]
/// or [SizedBox].
///
/// When [onLoadMore] is set and [hasMore] is true, it is called once when the
/// scroll position comes within [loadMoreThreshold] of the end. Set [loading]
/// while a request is pending. A non-null [error] shows a retry footer that
/// calls [onRetry], or [onLoadMore] when [onRetry] is omitted.
class TrMasonry extends StatefulWidget {
  const TrMasonry({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.minWidth = 200,
    this.maxColumns = 4,
    this.gap = 12,
    this.padding = EdgeInsets.zero,
    this.controller,
    this.physics,
    this.onLoadMore,
    this.hasMore = false,
    this.loading = false,
    this.error,
    this.onRetry,
    this.loadMoreThreshold = 240,
    this.empty,
    this.endLabel = '没有更多了',
    this.errorWidget,
    this.endLabelWidget,
    this.animation = TrMasonryAnimation.fade,
    this.lazy = true,
  }) : assert(itemCount >= 0),
       assert(minWidth > 0),
       assert(maxColumns > 0),
       assert(gap >= 0),
       assert(loadMoreThreshold >= 0);

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// The preferred minimum column width used to calculate the column count.
  final double minWidth;

  /// The maximum number of columns.
  final int maxColumns;

  /// The space between columns and between items in the same column.
  final double gap;

  final EdgeInsetsGeometry padding;
  final ScrollController? controller;
  final ScrollPhysics? physics;

  /// Called when the viewport is within [loadMoreThreshold] of the current end.
  ///
  /// Called at most once until [loading], [itemCount], [hasMore] or [error]
  /// changes.
  final VoidCallback? onLoadMore;

  /// Whether another page is available.
  final bool hasMore;

  /// Whether the first page or another page is currently loading.
  final bool loading;

  /// The message for a failed page load.
  final String? error;

  /// Replaces the default error message while keeping the retry action.
  final Widget? errorWidget;

  /// Retries a failed page load. Defaults to [onLoadMore].
  final VoidCallback? onRetry;

  /// How close to the end, in pixels, the next page starts loading.
  final double loadMoreThreshold;

  /// Shown when [itemCount] is zero and no request is active.
  final Widget? empty;

  /// Shown after the last item once [hasMore] turns false. Set to null to hide.
  final String? endLabel;

  /// Replaces [endLabel] with custom content.
  final Widget? endLabelWidget;

  /// How width and column-count changes are animated. Respects reduced-motion
  /// settings through `context.feedbackTime`.
  final TrMasonryAnimation animation;

  /// Whether [itemBuilder] runs only for items requested by the viewport.
  ///
  /// When false, widget configurations for every item are created up front.
  /// Child elements and layout remain managed by the sliver viewport.
  final bool lazy;

  @override
  State<TrMasonry> createState() => _TrMasonryState();
}

class _TrMasonryState extends State<TrMasonry>
    with SingleTickerProviderStateMixin {
  ScrollController? _ownController;
  ScrollController get _controller => widget.controller ?? _ownController!;
  late final AnimationController _reflowController;
  late final _MasonryReflow _reflow;
  bool _requested = false;
  bool _checkScheduled = false;

  @override
  void initState() {
    super.initState();
    _reflowController = AnimationController(vsync: this, value: 1);
    _reflow = _MasonryReflow(_reflowController);
    if (widget.controller == null) _ownController = ScrollController();
    _controller.addListener(_handleScroll);
    _scheduleCheck();
  }

  @override
  void didUpdateWidget(covariant TrMasonry oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_handleScroll);
      if (oldWidget.controller == null) {
        _ownController?.dispose();
        _ownController = null;
      }
      if (widget.controller == null) _ownController = ScrollController();
      _controller.addListener(_handleScroll);
      _requested = false;
      _scheduleCheck();
    } else if (widget.itemCount != oldWidget.itemCount ||
        widget.hasMore != oldWidget.hasMore ||
        widget.loading != oldWidget.loading ||
        widget.error != oldWidget.error ||
        widget.onLoadMore != oldWidget.onLoadMore ||
        widget.onRetry != oldWidget.onRetry) {
      _requested = false;
      _scheduleCheck();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleScroll);
    _ownController?.dispose();
    _reflowController.dispose();
    super.dispose();
  }

  void _handleScroll() => _maybeLoadMore();

  void _scheduleCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (mounted) _maybeLoadMore();
    });
  }

  void _maybeLoadMore() {
    if (!mounted ||
        _requested ||
        widget.loading ||
        !widget.hasMore ||
        widget.error != null ||
        widget.onLoadMore == null) {
      return;
    }
    if (!_controller.hasClients) return;
    final position = _controller.position;
    if (!position.hasContentDimensions) return;
    if (position.maxScrollExtent - position.pixels > widget.loadMoreThreshold) {
      return;
    }
    _requested = true;
    widget.onLoadMore!();
  }

  @override
  Widget build(BuildContext context) {
    final adaptive = context.trAdaptive;
    final padding = widget.padding * adaptive.spacing;
    final pad = padding.resolve(Directionality.of(context));
    final gap = adaptive.space(widget.gap);
    final minWidth = adaptive.componentSize(widget.minWidth);
    final ui = context.ui;
    final duration = context.feedbackTime;
    final error = widget.error;
    Widget? footer;
    if (widget.itemCount > 0) {
      if (widget.loading) {
        footer = Padding(
          padding: EdgeInsets.symmetric(vertical: adaptive.space(18)),
          child: TrProgress(label: '正在加载'),
        );
      } else if (error != null) {
        footer = TrErrorLine(
          error,
          textWidget: widget.errorWidget,
          retry: widget.onRetry ?? widget.onLoadMore,
        );
      } else if (widget.onLoadMore != null &&
          !widget.hasMore &&
          (widget.endLabel != null || widget.endLabelWidget != null)) {
        footer = Padding(
          padding: EdgeInsets.symmetric(vertical: adaptive.space(18)),
          child: DefaultTextStyle.merge(
            style: ui.caption,
            textAlign: TextAlign.center,
            child:
                widget.endLabelWidget ??
                TrText(widget.endLabel!, textAlign: TextAlign.center),
          ),
        );
      }
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        assert(constraints.hasBoundedWidth, 'TrMasonry needs a bounded width');
        final innerWidth = constraints.maxWidth.isFinite
            ? (constraints.maxWidth - pad.horizontal).clamp(
                0.0,
                double.infinity,
              )
            : double.infinity;
        final columns = innerWidth.isFinite
            ? ((innerWidth + gap) / (minWidth + gap)).floor().clamp(
                1,
                widget.maxColumns,
              )
            : widget.maxColumns;
        Widget? state;
        if (widget.itemCount == 0) {
          if (widget.loading) {
            state = const TrProgress(label: '正在加载');
          } else if (error != null) {
            state = TrErrorLine(
              error,
              retry: widget.onRetry ?? widget.onLoadMore,
            );
          } else {
            state = widget.empty;
          }
        }
        final reflow = widget.animation == TrMasonryAnimation.reflow;
        final eagerItems = widget.lazy
            ? null
            : List<Widget>.generate(
                widget.itemCount,
                (index) => widget.itemBuilder(context, index),
                growable: false,
              );
        Widget buildItem(BuildContext context, int index) =>
            eagerItems?[index] ?? widget.itemBuilder(context, index);
        final grid = SliverMasonryGrid.count(
          crossAxisCount: columns,
          mainAxisSpacing: gap,
          crossAxisSpacing: gap,
          childCount: widget.itemCount,
          itemBuilder: reflow
              ? (context, index) => _ReflowItem(
                  reflow: _reflow,
                  index: index,
                  child: buildItem(context, index),
                )
              : buildItem,
        );
        final gridSliver = reflow
            ? _ReflowSliver(
                reflow: _reflow,
                columns: columns,
                gap: gap,
                duration: duration,
                child: grid,
              )
            : grid;
        final scrollView = CustomScrollView(
          controller: _controller,
          physics: widget.physics,
          slivers: [
            if (widget.itemCount > 0)
              SliverPadding(
                padding: footer == null
                    ? padding
                    : EdgeInsets.fromLTRB(pad.left, pad.top, pad.right, 0),
                sliver: gridSliver,
              )
            else if (state != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(padding: padding, child: state),
                ),
              ),
            if (footer != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    pad.left,
                    adaptive.space(16),
                    pad.right,
                    pad.bottom,
                  ),
                  child: footer,
                ),
              ),
          ],
        );
        return _MasonryFade(
          trigger: widget.animation == TrMasonryAnimation.fade ? columns : null,
          duration: widget.animation == TrMasonryAnimation.fade
              ? duration
              : Duration.zero,
          child: scrollView,
        );
      },
    );
  }
}

/// A sliver version of [TrMasonry] for use inside an existing
/// [CustomScrollView].
///
/// It keeps the same column calculation, natural item heights and reflow
/// animation, but leaves scrolling, page headers and load-more footers to the
/// parent. [TrMasonryAnimation.reflow] is supported; the fade animation is
/// specific to the complete [TrMasonry] widget.
class TrMasonrySliver extends StatefulWidget {
  const TrMasonrySliver({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.minWidth = 200,
    this.maxColumns = 4,
    this.gap = 12,
    this.animation = TrMasonryAnimation.reflow,
    this.lazy = true,
  }) : assert(itemCount >= 0),
       assert(minWidth > 0),
       assert(maxColumns > 0),
       assert(gap >= 0);

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double minWidth;
  final int maxColumns;
  final double gap;
  final TrMasonryAnimation animation;

  /// Whether [itemBuilder] runs only for items requested by the viewport.
  /// When false, widget configurations for every item are created up front.
  final bool lazy;

  @override
  State<TrMasonrySliver> createState() => _TrMasonrySliverState();
}

class _TrMasonrySliverState extends State<TrMasonrySliver>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reflowController = AnimationController(
    vsync: this,
    value: 1,
  );
  late final _MasonryReflow _reflow = _MasonryReflow(_reflowController);

  @override
  void dispose() {
    _reflowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adaptive = context.trAdaptive;
    final gap = adaptive.space(widget.gap);
    final minWidth = adaptive.componentSize(widget.minWidth);
    final duration = context.feedbackTime;
    final reflow = widget.animation == TrMasonryAnimation.reflow;
    final eagerItems = widget.lazy
        ? null
        : List<Widget>.generate(
            widget.itemCount,
            (index) => widget.itemBuilder(context, index),
            growable: false,
          );
    Widget buildItem(BuildContext context, int index) =>
        eagerItems?[index] ?? widget.itemBuilder(context, index);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final innerWidth = constraints.crossAxisExtent;
        final columns = innerWidth.isFinite
            ? ((innerWidth + gap) / (minWidth + gap)).floor().clamp(
                1,
                widget.maxColumns,
              )
            : widget.maxColumns;
        final grid = SliverMasonryGrid.count(
          crossAxisCount: columns,
          mainAxisSpacing: gap,
          crossAxisSpacing: gap,
          childCount: widget.itemCount,
          itemBuilder: reflow
              ? (context, index) => _ReflowItem(
                  reflow: _reflow,
                  index: index,
                  child: buildItem(context, index),
                )
              : buildItem,
        );
        if (!reflow) return grid;
        return _ReflowSliver(
          reflow: _reflow,
          columns: columns,
          gap: gap,
          duration: duration,
          child: grid,
        );
      },
    );
  }
}

/// Fades its child in after [trigger] changes without rebuilding the child.
class _MasonryFade extends StatefulWidget {
  const _MasonryFade({
    required this.trigger,
    required this.duration,
    required this.child,
  });

  final Object? trigger;
  final Duration duration;
  final Widget child;

  @override
  State<_MasonryFade> createState() => _MasonryFadeState();
}

class _MasonryFadeState extends State<_MasonryFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      value: 1,
      duration: widget.duration,
    );
    _opacity = _controller
        .drive(CurveTween(curve: Curves.easeOutCubic))
        .drive(Tween<double>(begin: .35, end: 1));
  }

  @override
  void didUpdateWidget(covariant _MasonryFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration == Duration.zero) {
      if (_controller.isAnimating) _controller.stop();
      if (_controller.value != 1) _controller.value = 1;
      return;
    }
    _controller.duration = widget.duration;
    if (widget.trigger != oldWidget.trigger) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _FadeBox(opacity: _opacity, child: widget.child);
}

class _FadeBox extends SingleChildRenderObjectWidget {
  const _FadeBox({required this.opacity, required super.child});

  final Animation<double> opacity;

  @override
  _RenderFadeBox createRenderObject(BuildContext context) =>
      _RenderFadeBox(opacity);

  @override
  void updateRenderObject(BuildContext context, _RenderFadeBox renderObject) {
    renderObject.opacity = opacity;
  }
}

class _RenderFadeBox extends RenderProxyBox {
  _RenderFadeBox(this._opacity)
    : _alpha = Color.getAlphaFromOpacity(_opacity.value.clamp(0.0, 1.0));

  Animation<double> _opacity;
  int _alpha;

  set opacity(Animation<double> value) {
    if (identical(value, _opacity)) return;
    if (attached) _opacity.removeListener(_handleAnimation);
    _opacity = value;
    if (attached) _opacity.addListener(_handleAnimation);
    _handleAnimation();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _opacity.addListener(_handleAnimation);
    _handleAnimation();
  }

  @override
  void detach() {
    _opacity.removeListener(_handleAnimation);
    super.detach();
  }

  void _handleAnimation() {
    final next = Color.getAlphaFromOpacity(_opacity.value.clamp(0.0, 1.0));
    if (next == _alpha) return;
    _alpha = next;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || _alpha == 0) {
      return;
    }
    if (_alpha == 255) {
      super.paint(context, offset);
      return;
    }
    context.pushOpacity(offset, _alpha, super.paint);
  }

  @override
  void dispose() {
    _opacity.removeListener(_handleAnimation);
    super.dispose();
  }
}

class _ReflowSliver extends SingleChildRenderObjectWidget {
  const _ReflowSliver({
    required this.reflow,
    required this.columns,
    required this.gap,
    required this.duration,
    required super.child,
  });

  final _MasonryReflow reflow;
  final int columns;
  final double gap;
  final Duration duration;

  @override
  _RenderReflowSliver createRenderObject(BuildContext context) =>
      _RenderReflowSliver(reflow, columns, gap, duration);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReflowSliver renderObject,
  ) {
    renderObject
      ..reflow = reflow
      ..columns = columns
      ..gap = gap
      ..duration = duration;
  }
}

class _RenderReflowSliver extends RenderProxySliver {
  _RenderReflowSliver(this._reflow, this._columns, this._gap, this._duration);

  _MasonryReflow _reflow;
  int _columns;
  double _gap;
  Duration _duration;

  set reflow(_MasonryReflow value) {
    if (identical(_reflow, value)) return;
    _reflow = value;
    markNeedsLayout();
  }

  set columns(int value) {
    if (_columns == value) return;
    _columns = value;
    markNeedsLayout();
  }

  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  set duration(Duration value) {
    _duration = value;
  }

  @override
  void performLayout() {
    super.performLayout();
    final childSliver = child;
    if (childSliver != null) {
      _reflow.afterLayout(
        childSliver,
        constraints,
        columns: _columns,
        gap: _gap,
        duration: _duration,
      );
    }
  }

  @override
  void dispose() {
    _reflow.detachSliver();
    super.dispose();
  }
}

class _ReflowItem extends SingleChildRenderObjectWidget {
  const _ReflowItem({
    required this.reflow,
    required this.index,
    required super.child,
  });

  final _MasonryReflow reflow;
  final int index;

  @override
  _RenderReflowItem createRenderObject(BuildContext context) =>
      reflow.createItem(index);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReflowItem renderObject,
  ) {
    renderObject.index = index;
  }
}

class _RenderReflowItem extends RenderProxyBox {
  _RenderReflowItem(
    this._reflow,
    this._index, [
    this._translation = Offset.zero,
  ]);

  final _MasonryReflow _reflow;
  int _index;
  Offset _translation;

  int get index => _index;

  set index(int value) {
    if (value == _index) return;
    _reflow.reindex(this, _index, value);
    _index = value;
  }

  Offset get translation => _translation;

  set translation(Offset value) {
    if (_translation == value) return;
    _translation = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    super.paint(
      context,
      _translation == Offset.zero ? offset : offset + _translation,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return child.hitTest(result, position: position - _translation);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(_translation.dx, _translation.dy, 0, 1);
    super.applyPaintTransform(child, transform);
  }

  @override
  void dispose() {
    _reflow.detach(this);
    super.dispose();
  }
}

class _MasonryReflow {
  _MasonryReflow(this.controller) {
    controller.addListener(_apply);
  }

  final AnimationController controller;
  final Map<int, _RenderReflowItem> _items = {};
  final Map<int, Offset> _lastPositions = {};
  final Map<int, Offset> _starts = {};
  int _lastColumns = 0;
  double _lastGap = 0;
  double _lastCrossAxisExtent = 0;
  bool _lastReversed = false;
  bool _hasLayout = false;

  Offset _currentOffset(int index) {
    final start = _starts[index];
    if (start == null || controller.value >= 1) return Offset.zero;
    return Offset.lerp(
      start,
      Offset.zero,
      Curves.easeOutCubic.transform(controller.value),
    )!;
  }

  _RenderReflowItem createItem(int index) {
    final item = _RenderReflowItem(this, index, _currentOffset(index));
    _items[index] = item;
    return item;
  }

  void reindex(_RenderReflowItem item, int oldIndex, int newIndex) {
    if (_items[oldIndex] == item) _items.remove(oldIndex);
    _items[newIndex] = item;
    item.translation = _currentOffset(newIndex);
  }

  void detach(_RenderReflowItem item) {
    if (identical(_items[item.index], item)) _items.remove(item.index);
  }

  void detachSliver() {
    _lastPositions.clear();
    _starts.clear();
    _hasLayout = false;
  }

  void _apply() {
    final value = controller.value;
    final complete = value >= 1;
    final t = complete ? 1.0 : Curves.easeOutCubic.transform(value);
    for (final entry in _items.entries) {
      final start = _starts[entry.key];
      entry.value.translation = start == null
          ? Offset.zero
          : Offset.lerp(start, Offset.zero, t)!;
    }
    if (complete && _starts.isNotEmpty) _starts.clear();
  }

  void afterLayout(
    RenderSliver sliver,
    SliverConstraints constraints, {
    required int columns,
    required double gap,
    required Duration duration,
  }) {
    final geometry = sliver.geometry;
    if (geometry == null || geometry.scrollOffsetCorrection != null) return;
    final stride = (constraints.crossAxisExtent + gap) / columns;
    final reversed = axisDirectionIsReversed(constraints.crossAxisDirection);
    final newPositions = <int, Offset>{};
    sliver.visitChildren((child) {
      if (child is! RenderBox) return;
      final data = child.parentData;
      if (data is! SliverMasonryGridParentData) return;
      final index = data.index;
      final lane = data.crossAxisIndex;
      final layoutOffset = data.layoutOffset;
      if (index == null || lane == null || layoutOffset == null) return;
      final laneIndex = reversed ? columns - 1 - lane : lane;
      newPositions[index] = Offset(
        laneIndex * stride,
        layoutOffset - constraints.scrollOffset,
      );
    });
    final changed =
        _hasLayout &&
        (columns != _lastColumns ||
            gap != _lastGap ||
            constraints.crossAxisExtent != _lastCrossAxisExtent ||
            reversed != _lastReversed);
    _hasLayout = true;
    _lastColumns = columns;
    _lastGap = gap;
    _lastCrossAxisExtent = constraints.crossAxisExtent;
    _lastReversed = reversed;
    if (changed) {
      if (duration > Duration.zero && _lastPositions.isNotEmpty) {
        final starts = <int, Offset>{};
        for (final entry in newPositions.entries) {
          final old = _lastPositions[entry.key];
          if (old == null) continue;
          final delta = old + _currentOffset(entry.key) - entry.value;
          if (delta != Offset.zero) starts[entry.key] = delta;
        }
        _starts
          ..clear()
          ..addAll(starts);
        controller.duration = duration;
        controller.forward(from: 0);
      } else {
        _starts.clear();
        controller.stop();
        if (controller.value != 1) controller.value = 1;
      }
    }
    _lastPositions
      ..clear()
      ..addAll(newPositions);
    _apply();
  }
}
