import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// A fast scroll view with a scrollbar that fades after scrolling stops.
class TrFastScrollView extends StatefulWidget {
  const TrFastScrollView({super.key, required this.slivers});
  final List<Widget> slivers;

  @override
  State<TrFastScrollView> createState() => _FastScrollViewState();
}

class _FastScrollViewState extends State<TrFastScrollView> {
  final controller = ScrollController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
    child: RawScrollbar(
      controller: controller,
      interactive: true,
      timeToFade: const Duration(seconds: 1),
      thumbColor: context.ui.muted,
      radius: const Radius.circular(8),
      thickness: 10,
      minThumbLength: 48,
      mainAxisMargin: 6,
      crossAxisMargin: 4,
      padding: EdgeInsets.zero,
      child: CustomScrollView(controller: controller, slivers: widget.slivers),
    ),
  );
}
