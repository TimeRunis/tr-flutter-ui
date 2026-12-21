import 'package:material_ui/material_ui.dart';

import 'theme.dart';

enum TrButtonStyle { primary, secondary, ghost, danger }

/// A controlled action. Set [loading] while a request is pending. Pass
/// [foregroundColor] to override the automatic contrasting ink.
class TrButton extends StatelessWidget {
  const TrButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.style = TrButtonStyle.primary,
    this.foregroundColor,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final TrButtonStyle style;
  final Color? foregroundColor;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ui = context.ui;
    final fill = switch (style) {
      TrButtonStyle.primary => context.primaryFill,
      TrButtonStyle.secondary => ui.soft,
      TrButtonStyle.ghost => Colors.transparent,
      TrButtonStyle.danger => ui.danger,
    };
    final themedInk = style == TrButtonStyle.primary
        ? theme.filledButtonTheme.style?.foregroundColor?.resolve({})
        : null;
    final ink =
        foregroundColor ??
        themedInk ??
        switch (style) {
          TrButtonStyle.primary || TrButtonStyle.danger => readableOn(fill),
          TrButtonStyle.secondary => ui.ink,
          TrButtonStyle.ghost => context.accent,
        };
    return FilledButton(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(64, 46),
        visualDensity: VisualDensity.standard,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        backgroundColor: fill,
        foregroundColor: ink,
        disabledBackgroundColor: loading ? fill : ui.soft,
        disabledForegroundColor: loading ? ink : ui.muted,
        overlayColor: ink,
      ),
      onPressed: loading ? null : onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading) ...[
            SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: ink,
                semanticsLabel: '处理中',
              ),
            ),
            const SizedBox(width: 8),
          ] else if (icon != null) ...[
            Icon(icon, size: 17),
            const SizedBox(width: 8),
          ],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

extension on BuildContext {
  Color get primaryFill =>
      Theme.of(this).filledButtonTheme.style?.backgroundColor?.resolve({}) ??
      accent;
}

/// A link-style action. Routing and URL launching belong to the host app.
class TrLink extends StatelessWidget {
  const TrLink(this.label, {super.key, required this.onTap, this.icon});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: context.highlight,
        minimumSize: const Size(44, 44),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                decoration: TextDecoration.underline,
                decorationColor: onTap == null
                    ? context.ui.muted
                    : context.highlight,
              ),
            ),
          ),
          if (icon != null) Icon(icon, size: 15),
        ],
      ),
    ),
  );
}
