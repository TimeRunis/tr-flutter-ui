import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'theme.dart';

/// A fast scroll view with a scrollbar that fades after scrolling stops.
class TrFastScrollView extends StatefulWidget {
  const TrFastScrollView({super.key, this.controller, required this.slivers});

  /// Optional controller shared with other scroll-aware widgets.
  ///
  /// When omitted, the view manages its own controller.
  final ScrollController? controller;

  /// Slivers that define their own child-building strategy. Use a builder
  /// delegate such as `SliverList.builder` for large collections.
  final List<Widget> slivers;

  @override
  State<TrFastScrollView> createState() => _FastScrollViewState();
}

/// A vertically scrolling list with TR UI's fading scrollbar.
///
/// Item builders are lazy by default. Set [lazy] to false to invoke
/// [itemBuilder] for every item during the list build. The sliver still mounts
/// and lays out visible children as the user scrolls.
class TrListView extends StatelessWidget {
  const TrListView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.lazy = true,
    this.controller,
    this.padding = EdgeInsets.zero,
    this.physics,
    this.itemExtent,
    this.empty,
  }) : assert(itemCount >= 0),
       assert(itemExtent == null || itemExtent > 0);

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Whether [itemBuilder] runs only for visible and cached items.
  ///
  /// When false, widget configurations for every item are created up front.
  /// Child elements and layout remain managed by the sliver viewport.
  final bool lazy;

  /// Optional shared vertical scroll controller.
  final ScrollController? controller;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics? physics;

  /// Uses fixed-height rows when supplied. The value is a logical pixel size
  /// and follows `TrAdaptiveScope` component scaling.
  final double? itemExtent;

  /// Optional content shown when [itemCount] is zero.
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    final children = lazy
        ? null
        : List<Widget>.generate(
            itemCount,
            (index) => itemBuilder(context, index),
            growable: false,
          );
    final delegate = children == null
        ? SliverChildBuilderDelegate(itemBuilder, childCount: itemCount)
        : SliverChildListDelegate(children);
    final adaptive = context.trAdaptive;
    final resolvedPadding = padding * adaptive.spacing;
    final list = itemExtent == null
        ? SliverList(delegate: delegate)
        : SliverFixedExtentList(
            delegate: delegate,
            itemExtent: adaptive.componentSize(itemExtent!),
          );

    return TrFastScrollView(
      controller: controller,
      slivers: [
        if (itemCount > 0)
          SliverPadding(padding: resolvedPadding, sliver: list)
        else if (empty != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(padding: resolvedPadding, child: empty),
          ),
      ],
    );
  }
}

class _FastScrollViewState extends State<TrFastScrollView> {
  final _internalController = ScrollController();

  ScrollController get _controller => widget.controller ?? _internalController;

  @override
  void dispose() {
    _internalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
    child: RawScrollbar(
      controller: _controller,
      interactive: true,
      timeToFade: const Duration(seconds: 1),
      thumbColor: context.ui.muted,
      radius: Radius.circular(context.trAdaptive.componentSize(8)),
      thickness: context.trAdaptive.componentSize(10),
      minThumbLength: context.trAdaptive.componentSize(48),
      mainAxisMargin: context.trAdaptive.space(6),
      crossAxisMargin: context.trAdaptive.space(4),
      padding: EdgeInsets.zero,
      child: CustomScrollView(controller: _controller, slivers: widget.slivers),
    ),
  );
}
