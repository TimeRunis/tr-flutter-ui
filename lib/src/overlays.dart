import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'controls.dart';
import 'motion.dart';
import 'row.dart';
import 'theme.dart';
import 'text.dart';

class TrPopupMenu<T extends Object> extends StatelessWidget {
  const TrPopupMenu({
    super.key,
    required this.items,
    required this.onSelected,
    this.tooltip = '更多操作',
    this.icon = LucideIcons.ellipsis,
    this.disabled = const {},
    this.itemBuilder,
  });
  final Map<T, String> items;
  final ValueChanged<T>? onSelected;
  final Set<T> disabled;
  final String tooltip;
  final IconData icon;
  final Widget Function(T value, String label)? itemBuilder;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final adaptive = context.trAdaptive;
    final enabled = onSelected != null && items.isNotEmpty;
    return MenuAnchor(
      animated: true,
      alignmentOffset: Offset(0, adaptive.space(4)),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(ui.canvas),
        shadowColor: const WidgetStatePropertyAll(Colors.black26),
        elevation: const WidgetStatePropertyAll(4),
        padding: WidgetStatePropertyAll(EdgeInsets.all(adaptive.space(4))),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            side: BorderSide(color: ui.line),
            borderRadius: BorderRadius.circular(adaptive.componentSize(16)),
          ),
        ),
      ),
      menuChildren: [
        for (final entry in items.entries)
          Padding(
            padding: EdgeInsets.all(adaptive.space(4)),
            child: MenuItemButton(
              onPressed: enabled && !disabled.contains(entry.key)
                  ? () => onSelected!(entry.key)
                  : null,
              clipBehavior: Clip.antiAlias,
              style: ButtonStyle(
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                minimumSize: WidgetStatePropertyAll(
                  Size(adaptive.componentSize(184), adaptive.componentSize(44)),
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      adaptive.componentSize(10),
                    ),
                  ),
                ),
              ),
              child: SizedBox(
                width: adaptive.componentSize(184),
                child: TrRow(
                  title:
                      itemBuilder?.call(entry.key, entry.value) ??
                      TrText(
                        entry.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        autoContrast: false,
                      ),
                  enabled: !disabled.contains(entry.key),
                  minHeight: 44,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: Colors.transparent,
                ),
              ),
            ),
          ),
      ],
      builder: (context, controller, child) => TrToolButton(
        icon,
        tooltip,
        enabled
            ? () {
                if (controller.isOpen) {
                  controller.close();
                } else {
                  controller.open();
                }
              }
            : null,
      ),
    );
  }
}

class TrTooltip extends StatelessWidget {
  const TrTooltip(
    this.message, {
    super.key,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 400),
    this.richMessage,
  });
  final String message;
  final Widget child;
  final Duration waitDuration;
  final InlineSpan? richMessage;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: richMessage == null ? message : null,
    richMessage: richMessage,
    waitDuration: waitDuration,
    textStyle: TextStyle(
      color: context.ui.canvas,
      fontSize: context.trAdaptive.text * 13,
    ),
    padding: EdgeInsets.symmetric(
      horizontal: context.trAdaptive.space(12),
      vertical: context.trAdaptive.space(8),
    ),
    decoration: BoxDecoration(
      color: context.ui.ink,
      borderRadius: BorderRadius.circular(context.trAdaptive.componentSize(10)),
    ),
    child: child,
  );
}

class _PanelBody extends StatelessWidget {
  const _PanelBody(this.title, this.builder);
  final Widget title;
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      context.trAdaptive.space(20),
      context.trAdaptive.space(12),
      context.trAdaptive.space(20),
      context.trAdaptive.space(20) + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 0,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: DefaultTextStyle.merge(
                  style: context.ui.title,
                  child: title,
                ),
              ),
            ),
            TrToolButton(LucideIcons.x, '关闭', () => Navigator.pop(context)),
          ],
        ),
        SizedBox(height: context.trAdaptive.space(12)),
        Flexible(
          child: SingleChildScrollView(child: Builder(builder: builder)),
        ),
      ],
    ),
  );
}

/// Show a scrollable side panel and return the value passed to Navigator.pop.
Future<T?> showTrDrawer<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  Widget? titleWidget,
  double width = 400,
  bool fromStart = false,
}) {
  assert(width > 0);
  final left = fromStart == (Directionality.of(context) == TextDirection.ltr);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black38,
    transitionDuration: context.motion,
    transitionBuilder: (_, animation, _, child) => TrMotionBuilder(
      animation: animation,
      child: child,
      builder: (t, child) => FractionalTranslation(
        translation: Offset((left ? -1 : 1) * (1 - t), 0),
        child: child,
      ),
    ),
    pageBuilder: (routeContext, _, _) => themes.wrap(
      Align(
        alignment: left ? Alignment.centerLeft : Alignment.centerRight,
        child: SizedBox(
          width: routeContext.trAdaptive.componentSize(width),
          height: double.infinity,
          child: Material(
            key: const ValueKey('tr-drawer-surface'),
            color: routeContext.ui.canvas,
            child: SafeArea(
              child: _PanelBody(
                titleWidget ?? TrText(title, style: routeContext.ui.title),
                builder,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<T?> showTrSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  Widget? titleWidget,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final radius = context.trAdaptive.componentSize(24);
  return navigator.push<T>(
    ModalBottomSheetRoute<T>(
      // Keep the route attached to the navigator's live theme. The inner
      // Material reads TrPalette on every build so an open sheet can recolor.
      capturedThemes: themes,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: context.dialogMotion,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
      ),
      backgroundColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      builder: (routeContext) => Material(
        key: const ValueKey('tr-sheet-surface'),
        color: routeContext.ui.canvas,
        child: SafeArea(
          top: false,
          child: _PanelBody(
            titleWidget ?? TrText(title, style: routeContext.ui.title),
            builder,
          ),
        ),
      ),
    ),
  );
}
