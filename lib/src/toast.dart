import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'motion.dart';
import 'text.dart';
import 'theme.dart';

// Each navigator owns its positions. A discarded overlay must not be kept
// alive by a global registry.
final _toasts = Expando<Map<Alignment, OverlayEntry>>();

/// Shows a content-sized message in the nearest [Overlay].
///
/// [alignment] is relative to the safe area above the keyboard. Different
/// positions may coexist. A new toast at the same position replaces the old
/// one and restarts its [duration]. [margin] and [padding] are unscaled values.
/// [messageWidget] replaces the default text. Tapping [action] closes only
/// this toast before running its callback.
void showTrToast(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 3),
  AlignmentGeometry alignment = Alignment.bottomCenter,
  EdgeInsetsGeometry margin = const EdgeInsets.all(16),
  EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 10,
  ),
  SnackBarAction? action,
  Widget? messageWidget,
}) {
  assert(!duration.isNegative);
  final overlay = Overlay.of(context);
  final direction = Directionality.of(context);
  final position = alignment.resolve(direction);
  final entries = _toasts[overlay] ??= {};
  final themes = InheritedTheme.capture(from: context, to: overlay.context);
  late final OverlayEntry entry;
  void close() {
    if (entries[position] == entry) _removeToast(entries, position);
  }

  Widget toast = _Toast(
    duration: duration,
    fadeDuration: context.feedbackTime,
    alignment: position,
    margin: margin,
    padding: padding,
    onClose: close,
    action: action,
    child: messageWidget ?? TrText(message, autoContrast: false),
  );
  // Local adaptive overrides sit below the navigator. Keep app-wide scopes
  // live and let automatic scales follow window resizes.
  final scope = context.getInheritedWidgetOfExactType<TrAdaptiveScope>();
  if (scope != null &&
      scope !=
          overlay.context.getInheritedWidgetOfExactType<TrAdaptiveScope>()) {
    toast = TrAdaptiveScope(
      enabled: scope.enabled,
      componentScale: scope.componentScale,
      iconScale: scope.iconScale,
      spacingScale: scope.spacingScale,
      textScale: scope.textScale,
      lineHeightScale: scope.lineHeightScale,
      letterSpacingScale: scope.letterSpacingScale,
      child: toast,
    );
  }
  final child = themes.wrap(
    Directionality(textDirection: direction, child: toast),
  );
  entry = OverlayEntry(
    maintainState: true,
    builder: (_) => Positioned.fill(child: child),
  );
  _removeToast(entries, position);
  entries[position] = entry;
  overlay.insert(entry);
}

/// Immediately hides the toast at [alignment], or all toasts in this overlay
/// when [alignment] is omitted. Does not affect Material snack bars.
void hideTrToast(BuildContext context, {AlignmentGeometry? alignment}) {
  final entries = _toasts[Overlay.of(context)];
  if (entries == null) return;
  if (alignment != null) {
    _removeToast(entries, alignment.resolve(Directionality.of(context)));
  } else {
    for (final position in entries.keys.toList()) {
      _removeToast(entries, position);
    }
  }
}

void _removeToast(Map<Alignment, OverlayEntry> entries, Alignment position) {
  entries.remove(position)
    ?..remove()
    ..dispose();
}

class _Toast extends StatefulWidget {
  const _Toast({
    required this.duration,
    required this.fadeDuration,
    required this.alignment,
    required this.margin,
    required this.padding,
    required this.onClose,
    required this.action,
    required this.child,
  });

  final Duration duration, fadeDuration;
  final Alignment alignment;
  final EdgeInsetsGeometry margin, padding;
  final VoidCallback onClose;
  final SnackBarAction? action;
  final Widget child;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _fade;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this, duration: widget.fadeDuration)
      ..forward();
    _timer = Timer(widget.fadeDuration + widget.duration, () {
      if (!TickerMode.valuesOf(context).enabled) {
        widget.onClose();
        return;
      }
      _fade.reverse().then((_) {
        if (mounted) widget.onClose();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adaptive = context.trAdaptive;
    final theme = SnackBarTheme.of(context);
    final fill = theme.backgroundColor ?? context.ui.ink;
    final style = Theme.of(context).textTheme.bodyMedium!
        .copyWith(color: readableOn(fill))
        .merge(theme.contentTextStyle);
    final surface = Material(
      color: fill,
      textStyle: style,
      elevation: theme.elevation ?? 4,
      borderRadius: BorderRadius.circular(adaptive.componentSize(14)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        primary: false,
        padding: widget.padding * adaptive.spacing,
        child: IconTheme.merge(
          data: IconThemeData(color: style.color),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: adaptive.space(12),
            runSpacing: adaptive.space(4),
            children: [
              widget.child,
              if (widget.action case final action?) _action(action),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: MediaQuery.viewInsetsOf(context),
      child: SafeArea(
        child: Padding(
          padding: widget.margin * adaptive.spacing,
          child: Align(
            alignment: widget.alignment,
            child: FadeTransition(
              opacity: _fade,
              child: Semantics(
                container: true,
                liveRegion: true,
                onDismiss: widget.onClose,
                child: surface,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // SnackBarAction calls hideCurrentSnackBar after firing. Isolate it so
  // unrelated Material snack bars, including ones opened by the callback, stay.
  Widget _action(SnackBarAction action) => ScaffoldMessenger(
    child: SnackBarAction(
      key: action.key,
      label: action.label,
      textColor: action.textColor,
      disabledTextColor: action.disabledTextColor,
      backgroundColor: action.backgroundColor,
      disabledBackgroundColor: action.disabledBackgroundColor,
      onPressed: () {
        widget.onClose();
        action.onPressed();
      },
    ),
  );
}
