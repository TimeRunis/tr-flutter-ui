import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'buttons.dart';
import 'theme.dart';
import 'display.dart';
import 'text.dart';
import 'motion.dart';
import 'panel_transition.dart';

export 'panel_transition.dart' show TrPanelAnchor, showTrPanel;

class TrPresenceDot extends StatelessWidget {
  const TrPresenceDot(this.online, {super.key});
  final bool online;
  @override
  Widget build(BuildContext context) => Semantics(
    label: online ? '在线' : '离线',
    child: Container(
      width: context.trAdaptive.componentSize(12),
      height: context.trAdaptive.componentSize(12),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: online ? const Color(0xff26bf70) : const Color(0xff94999e),
        border: Border.all(
          width: context.trAdaptive.componentSize(1.7),
          color: context.ui.canvas,
        ),
      ),
    ),
  );
}

class TrAvatar extends StatelessWidget {
  const TrAvatar(
    this.name, {
    super.key,
    this.size = 36,
    this.icon,
    this.image,
    this.photo,
  });
  final ImageProvider? image;
  final Widget? photo;
  final String name;
  final IconData? icon;
  final double size;
  @override
  Widget build(BuildContext context) {
    final adaptive = context.trAdaptive;
    final diameter = adaptive.componentSize(size);
    final ui = context.ui;
    final colors = const [
      Color(0xff5e77b4),
      Color(0xff987751),
      Color(0xff408574),
      Color(0xff9262b7),
      Color(0xffb55f53),
    ];
    final color = colors[name.runes.fold(0, (a, b) => a + b) % colors.length];
    if (image != null || photo != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(
          icon == null ? diameter / 2 : diameter * .34,
        ),
        child:
            photo ??
            TrImage(
              image: image!,
              width: size,
              height: size,
              borderRadius: BorderRadius.zero,
              errorBuilder: (_, _, _) => TrAvatar(name, size: size, icon: icon),
            ),
      );
    }
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: icon == null
            ? color.withValues(alpha: ui.dark ? 0.26 : .15)
            : context.selectionTint,
        borderRadius: BorderRadius.circular(
          icon == null ? diameter / 2 : diameter * .34,
        ),
      ),
      child: icon == null
          ? TrText(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: size * .41,
                fontWeight: FontWeight.w600,
                color: Color.lerp(color, ui.ink, ui.dark ? 0.55 : .25),
              ),
            )
          : TrIcon(icon, size: size * .52, color: context.accent),
    );
  }
}

class TrToolButton extends StatelessWidget {
  const TrToolButton(
    this.icon,
    this.hint,
    this.onTap, {
    super.key,
    this.size = 19,
    this.foregroundColor,
  });
  final IconData icon;
  final String hint;
  final VoidCallback? onTap;
  final double size;
  final Color? foregroundColor;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: hint,
    onPressed: onTap,
    icon: TrIcon(icon, size: size),
    style: IconButton.styleFrom(
      foregroundColor: foregroundColor ?? context.accent,
      minimumSize: Size.square(context.trAdaptive.touchTarget(44)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          context.trAdaptive.componentSize(12),
        ),
      ),
    ),
  );
}

class TrBusy extends StatelessWidget {
  const TrBusy({super.key, this.size = 20});
  final double size;
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox.square(
      dimension: context.trAdaptive.componentSize(size),
      child: CircularProgressIndicator(
        strokeWidth: context.trAdaptive.componentSize(2),
      ),
    ),
  );
}

class TrEmptyView extends StatelessWidget {
  const TrEmptyView(
    this.title, {
    super.key,
    this.hint,
    this.icon,
    this.action,
    this.titleWidget,
    this.hintWidget,
  });
  final String title;
  final String? hint;
  final Widget? titleWidget, hintWidget;
  final IconData? icon;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(context.trAdaptive.space(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 0,
          children: [
            if (icon == null)
              TrIcon(LucideIcons.inbox, color: ui.muted, size: 36)
            else
              TrIcon(icon, color: ui.muted, size: 28),
            SizedBox(height: context.trAdaptive.space(16)),
            DefaultTextStyle.merge(
              style: icon == null ? ui.heading : ui.title,
              textAlign: TextAlign.center,
              child: titleWidget ?? TrText(title, textAlign: TextAlign.center),
            ),
            if (hintWidget != null || hint != null)
              Padding(
                padding: EdgeInsets.only(top: context.trAdaptive.space(8)),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: ui.muted, height: 1.5),
                  textAlign: TextAlign.center,
                  child:
                      hintWidget ?? TrText(hint!, textAlign: TextAlign.center),
                ),
              ),
            if (action != null)
              Padding(
                padding: EdgeInsets.only(top: context.trAdaptive.space(18)),
                child: action!,
              ),
          ],
        ),
      ),
    );
  }
}

class TrErrorLine extends StatelessWidget {
  const TrErrorLine(this.text, {super.key, this.retry, this.textWidget});
  final String text;
  final VoidCallback? retry;
  final Widget? textWidget;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      vertical: context.trAdaptive.space(6),
      horizontal: context.trAdaptive.space(12),
    ),
    child: Row(
      children: [
        TrIcon(LucideIcons.circleAlert, color: context.ui.danger, size: 16),
        SizedBox(width: context.trAdaptive.space(7)),
        Expanded(
          child: DefaultTextStyle.merge(
            style: TextStyle(color: context.ui.danger, fontSize: 13),
            child: textWidget ?? TrText(text),
          ),
        ),
        if (retry != null)
          TrButton(
            '重试',
            onPressed: retry,
            style: TrButtonStyle.ghost,
            compact: true,
          ),
      ],
    ),
  );
}

class TrTabs extends StatelessWidget {
  const TrTabs(
    this.labels,
    this.selected,
    this.onSelect, {
    super.key,
    this.labelWidgets,
    this.labelBuilder,
    this.tabPaddingBuilder,
    this.padding = const EdgeInsets.all(5),
  }) : assert(labelWidgets == null || labelWidgets.length == labels.length);
  final List<String> labels;

  /// Optional static content for each tab. The list length must match
  /// [labels].
  final List<Widget>? labelWidgets;

  /// Builds custom content for a tab and receives its index, default label and
  /// current selected state. This takes precedence over [labelWidgets].
  final Widget Function(int index, String label, bool selected)? labelBuilder;

  /// Returns per-tab content padding for each label. When omitted, a compact
  /// 2px inset is used on each side and scaled by `TrAdaptiveScope`.
  final EdgeInsetsGeometry Function(
    BuildContext context,
    int index,
    String label,
    bool selected,
    double availableWidth,
  )?
  tabPaddingBuilder;
  final int selected;
  final ValueChanged<int> onSelect;

  /// Inner space between the segmented track and its tab buttons.
  ///
  /// The default follows the same compact inset used by the framework's
  /// surface controls. It is scaled by `TrAdaptiveScope`.
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty) return const SizedBox.shrink();
    final adaptive = context.trAdaptive;
    final ui = context.ui;
    final position = labels.length == 1
        ? .5
        : selected.clamp(0, labels.length - 1) / (labels.length - 1);
    final thumb = ui.dark ? ui.selected : ui.canvas;
    Widget label(int index) =>
        labelBuilder?.call(index, labels[index], index == selected) ??
        labelWidgets?[index] ??
        TrText(labels[index], autoContrast: false);
    return Container(
      key: const ValueKey('tr-tabs-track'),
      width: double.infinity,
      padding: padding * adaptive.spacing,
      decoration: BoxDecoration(
        color: ui.soft,
        borderRadius: BorderRadius.circular(adaptive.componentSize(12)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: context.feedbackTime,
              curve: Curves.easeOutCubic,
              alignment: Alignment(-1 + 2 * position, 0),
              child: FractionallySizedBox(
                widthFactor: 1 / labels.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: thumb,
                    borderRadius: BorderRadius.circular(
                      adaptive.componentSize(9),
                    ),
                    border: Border.all(color: ui.line),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => Semantics(
                      key: ValueKey('tab-inset-$i'),
                      selected: i == selected,
                      child: TextButton(
                        onPressed: () => onSelect(i),
                        style: TextButton.styleFrom(
                          minimumSize: Size(0, adaptive.componentSize(36)),
                          padding:
                              tabPaddingBuilder?.call(
                                context,
                                i,
                                labels[i],
                                i == selected,
                                constraints.maxWidth,
                              ) ??
                              EdgeInsets.all(adaptive.space(2)),
                          foregroundColor: i == selected
                              ? context.accent
                              : ui.muted,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              adaptive.componentSize(9),
                            ),
                          ),
                        ),
                        child: DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: i == selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                          child: label(i),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class TrPanelDialog extends StatelessWidget {
  const TrPanelDialog(this.title, this.body, {super.key, this.titleWidget});
  final String title;
  final Widget? titleWidget;
  final Widget body;
  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetAnimationDuration: context.feedbackTime,
    insetPadding: EdgeInsets.symmetric(
      horizontal: context.trAdaptive.space(16),
      vertical: context.trAdaptive.space(20),
    ),
    child: TrPanelSurface(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.trAdaptive.componentSize(420),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.trAdaptive.space(22),
            context.trAdaptive.space(14),
            context.trAdaptive.space(22),
            context.trAdaptive.space(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 0,
            children: [
              Row(
                children: [
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: context.ui.title,
                      child: titleWidget ?? TrText(title),
                    ),
                  ),
                  TrToolButton(
                    LucideIcons.x,
                    '关闭',
                    () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(height: context.trAdaptive.space(12)),
              body,
            ],
          ),
        ),
      ),
    ),
  );
}

Future<bool> showTrConfirm(
  BuildContext context,
  String title,
  String detail,
  String action, {
  Widget? titleWidget,
  Widget? detailWidget,
  Widget? actionWidget,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final result = await navigator.push<bool>(
    DialogRoute<bool>(
      context: context,
      // The app theme remains live above Navigator. Keep any local inherited
      // theme scopes, as the standard Flutter dialog helpers do.
      themes: themes,
      animationStyle: context.dialogMotion,
      builder: (ctx) => AlertDialog(
        title: titleWidget ?? TrText(title, style: ctx.ui.title),
        content: detailWidget ?? TrText(detail),
        actions: [
          TrButton(
            '取消',
            onPressed: () => Navigator.pop(ctx, false),
            style: TrButtonStyle.ghost,
            compact: true,
          ),
          TrButton(
            action,
            onPressed: () => Navigator.pop(ctx, true),
            style: TrButtonStyle.danger,
            compact: true,
            labelWidget: actionWidget,
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}
