import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'controls.dart';
import 'motion.dart';
import 'theme.dart';

class TrPopupMenu<T extends Object> extends StatelessWidget {
  const TrPopupMenu({
    super.key,
    required this.items,
    required this.onSelected,
    this.tooltip = '更多操作',
    this.icon = LucideIcons.ellipsis,
    this.disabled = const {},
  });
  final Map<T, String> items;
  final ValueChanged<T>? onSelected;
  final Set<T> disabled;
  final String tooltip;
  final IconData icon;

  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    enabled: onSelected != null && items.isNotEmpty,
    icon: Icon(icon, size: 19),
    tooltip: tooltip,
    onSelected: onSelected,
    position: PopupMenuPosition.under,
    elevation: 4,
    shadowColor: Colors.black26,
    popUpAnimationStyle: AnimationStyle(duration: context.feedbackTime),
    itemBuilder: (_) => [
      for (final entry in items.entries)
        PopupMenuItem<T>(
          value: entry.key,
          enabled: !disabled.contains(entry.key),
          child: Text(entry.value, style: const TextStyle(fontSize: 14)),
        ),
    ],
  );
}

class TrTooltip extends StatelessWidget {
  const TrTooltip(
    this.message, {
    super.key,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 400),
  });
  final String message;
  final Widget child;
  final Duration waitDuration;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: message,
    waitDuration: waitDuration,
    textStyle: TextStyle(color: context.ui.canvas, fontSize: 13),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: context.ui.ink,
      borderRadius: BorderRadius.circular(10),
    ),
    child: child,
  );
}

class _PanelBody extends StatelessWidget {
  const _PanelBody(this.title, this.builder);
  final String title;
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      12,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: context.ui.title),
              ),
            ),
            ToolButton(LucideIcons.x, '关闭', () => Navigator.pop(context)),
          ],
        ),
        const SizedBox(height: 12),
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
  double width = 400,
  bool fromStart = false,
}) {
  assert(width > 0);
  final left = fromStart == (Directionality.of(context) == TextDirection.ltr);
  final background = context.ui.canvas;
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: true).context,
  );
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black38,
    transitionDuration: context.motion,
    transitionBuilder: (_, animation, _, child) => MotionBuilder(
      animation: animation,
      child: child,
      builder: (t, child) => FractionalTranslation(
        translation: Offset((left ? -1 : 1) * (1 - t), 0),
        child: child,
      ),
    ),
    pageBuilder: (_, _, _) => themes.wrap(
      Align(
        alignment: left ? Alignment.centerLeft : Alignment.centerRight,
        child: SizedBox(
          width: width,
          height: double.infinity,
          child: Material(
            color: background,
            child: SafeArea(child: _PanelBody(title, builder)),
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
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  sheetAnimationStyle: context.dialogMotion,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  backgroundColor: context.ui.canvas,
  clipBehavior: Clip.antiAlias,
  builder: (_) => SafeArea(top: false, child: _PanelBody(title, builder)),
);
