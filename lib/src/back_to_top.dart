import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'display.dart';
import 'motion.dart';
import 'theme.dart';

/// Places a floating action over a scrollable child to return it to the top.
///
/// Pass the same [controller] to a vertical scrollable inside [child]. The
/// action appears after [threshold] pixels and animates the scroll position
/// back to zero when pressed.
class TrBackToTop extends StatefulWidget {
  const TrBackToTop({
    super.key,
    required this.controller,
    required this.child,
    this.threshold = 320,
    this.duration,
    this.curve = Curves.easeOutCubic,
    this.alignment = Alignment.bottomRight,
    this.padding = const EdgeInsets.all(16),
    this.tooltip = '回到顶部',
    this.icon = LucideIcons.arrowUp,
    this.buttonBuilder,
  }) : assert(threshold >= 0);

  /// Controller also assigned to a vertical scrollable within [child].
  final ScrollController controller;

  /// The scrollable content to display below the floating action.
  final Widget child;

  /// Scroll offset in logical pixels after which the action is shown.
  final double threshold;

  /// Scroll animation duration. Defaults to the current `TrMotionScope` value.
  final Duration? duration;

  /// Scroll animation curve.
  final Curve curve;

  /// Position of the action within the child bounds.
  final AlignmentGeometry alignment;

  /// Insets the action from the aligned edges.
  final EdgeInsetsGeometry padding;

  /// Tooltip and accessible name used by the default action.
  final String tooltip;

  /// Icon used by the default action.
  final IconData icon;

  /// Optional builder for a custom action. The callback scrolls to the top.
  final Widget Function(BuildContext context, VoidCallback onPressed)?
  buttonBuilder;

  @override
  State<TrBackToTop> createState() => _TrBackToTopState();
}

class _TrBackToTopState extends State<TrBackToTop> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_updateVisibility);
    _scheduleVisibilityUpdate();
  }

  @override
  void didUpdateWidget(covariant TrBackToTop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_updateVisibility);
      widget.controller.addListener(_updateVisibility);
    }
    if (oldWidget.controller != widget.controller ||
        oldWidget.threshold != widget.threshold) {
      _scheduleVisibilityUpdate();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateVisibility);
    super.dispose();
  }

  void _scheduleVisibilityUpdate() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateVisibility();
    });
  }

  void _updateVisibility() {
    final next =
        widget.controller.hasClients &&
        widget.controller.offset >
            context.trAdaptive.componentSize(widget.threshold);
    if (next != _visible && mounted) setState(() => _visible = next);
  }

  void _scrollToTop() {
    if (!widget.controller.hasClients) return;
    widget.controller.animateTo(
      0,
      duration: widget.duration ?? context.motion,
      curve: widget.curve,
    );
  }

  Widget _defaultButton(BuildContext context) {
    final ui = context.ui;
    return Material(
      color: ui.canvas,
      elevation: 3,
      shadowColor: Colors.black26,
      shape: CircleBorder(side: BorderSide(color: ui.line)),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: widget.tooltip,
        onPressed: _scrollToTop,
        icon: TrIcon(widget.icon, size: 18),
        style: IconButton.styleFrom(
          foregroundColor: context.accent,
          minimumSize: Size.square(context.trAdaptive.touchTarget(48)),
          fixedSize: Size.square(context.trAdaptive.touchTarget(48)),
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    clipBehavior: Clip.none,
    children: [
      widget.child,
      Positioned.fill(
        child: IgnorePointer(
          key: const ValueKey('tr-back-to-top-interaction'),
          ignoring: !_visible,
          child: ExcludeSemantics(
            excluding: !_visible,
            child: Align(
              alignment: widget.alignment,
              child: Padding(
                padding: widget.padding * context.trAdaptive.spacing,
                child: AnimatedOpacity(
                  opacity: _visible ? 1 : 0,
                  duration: context.feedbackTime,
                  curve: Curves.easeOut,
                  child: AnimatedScale(
                    scale: _visible ? 1 : .88,
                    duration: context.feedbackTime,
                    curve: Curves.easeOutCubic,
                    child:
                        widget.buttonBuilder?.call(context, _scrollToTop) ??
                        _defaultButton(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
