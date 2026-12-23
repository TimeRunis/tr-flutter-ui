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
  final List<Widget> slivers;

  @override
  State<TrFastScrollView> createState() => _FastScrollViewState();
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
