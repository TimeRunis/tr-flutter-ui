import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'theme.dart';
import 'display.dart';
import 'text.dart';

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
    this.compact = false,
    this.labelWidget,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final TrButtonStyle style;
  final Color? foregroundColor;
  final bool loading;
  final bool compact;
  final Widget? labelWidget;

  @override
  Widget build(BuildContext context) {
    final adaptive = context.trAdaptive;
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
        minimumSize: Size(
          adaptive.componentSize(64),
          adaptive.componentSize(compact ? 40 : 46),
        ),
        visualDensity: VisualDensity.standard,
        padding: EdgeInsets.symmetric(
          horizontal: adaptive.space(compact ? 16 : 20),
        ),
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
              dimension: adaptive.componentSize(16),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: ink,
                semanticsLabel: '处理中',
              ),
            ),
            SizedBox(width: adaptive.space(8)),
          ] else if (icon != null) ...[
            TrIcon(icon, size: 17),
            SizedBox(width: adaptive.space(8)),
          ],
          Flexible(
            child:
                labelWidget ??
                TrText(label, textAlign: TextAlign.center, autoContrast: false),
          ),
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
  const TrLink(
    this.label, {
    super.key,
    required this.onTap,
    this.icon,
    this.underline = true,
    this.foregroundColor,
    this.labelWidget,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool underline;
  final Color? foregroundColor;
  final Widget? labelWidget;
  @override
  Widget build(BuildContext context) {
    final ink = foregroundColor ?? context.highlight;
    return Semantics(
      link: true,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: ink,
          minimumSize: Size.square(context.trAdaptive.touchTarget(44)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: context.trAdaptive.space(6),
          children: [
            Flexible(
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  decoration: underline
                      ? TextDecoration.underline
                      : TextDecoration.none,
                  decorationColor: onTap == null ? context.ui.muted : ink,
                ),
                child:
                    labelWidget ??
                    TrText(
                      label,
                      autoContrast: false,
                      style: TextStyle(
                        decoration: underline
                            ? TextDecoration.underline
                            : TextDecoration.none,
                      ),
                    ),
              ),
            ),
            if (icon != null) TrIcon(icon, size: 15),
          ],
        ),
      ),
    );
  }
}
