import 'package:material_ui/material_ui.dart';

import 'column.dart';

import 'theme.dart';
import 'display.dart';
import 'text.dart';

class TrAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TrAppBar(
    this.title, {
    super.key,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.titleWidget,
  });
  final String title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget> actions;
  final bool automaticallyImplyLeading;
  @override
  Size get preferredSize => const Size.fromHeight(56);
  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: preferredSize.height,
    leading: leading,
    actions: actions,
    centerTitle: false,
    automaticallyImplyLeading: automaticallyImplyLeading,
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: context.ui.canvas,
    foregroundColor: context.ui.ink,
    titleSpacing: leading == null ? 16 : 0,
    title:
        titleWidget ??
        TrText(title, style: context.ui.title, overflow: TextOverflow.ellipsis),
    shape: Border(bottom: BorderSide(color: context.ui.line)),
  );
}

class TrDestination {
  const TrDestination(this.label, this.icon, {this.labelWidget});
  final String label;
  final IconData icon;
  final Widget? labelWidget;
}

/// A bottom bar or a vertical list for a drawer or sidebar.
class TrNavigationBar extends StatelessWidget {
  const TrNavigationBar({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.axis = Axis.horizontal,
  });
  final List<TrDestination> items;
  final int index;
  final ValueChanged<int> onChanged;
  final Axis axis;
  @override
  Widget build(BuildContext context) {
    assert(index >= 0 && index < items.length);
    final vertical = axis == Axis.vertical;
    final ui = context.ui;
    Widget tile(int i) {
      final active = i == index;
      final foreground = active ? context.accent : ui.muted;
      final label = DefaultTextStyle.merge(
        style: TextStyle(
          fontSize: vertical ? 14 : 12,
          color: foreground,
          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: items[i].labelWidget ?? TrText(items[i].label),
      );
      final icon = TrIcon(items[i].icon, size: 18, color: foreground);
      return Semantics(
        selected: active,
        button: true,
        child: Material(
          color: active ? context.selectionTint : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChanged(i),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: vertical ? 12 : 4,
                vertical: vertical ? 13 : 8,
              ),
              child: vertical
                  ? Row(
                      spacing: 12,
                      children: [
                        icon,
                        Expanded(child: label),
                      ],
                    )
                  : TrColumn(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [icon, label],
                    ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      bottom: !vertical,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: vertical
            ? TrColumn(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [for (int i = 0; i < items.length; i++) tile(i)],
              )
            : Row(
                spacing: 4,
                children: [
                  for (int i = 0; i < items.length; i++)
                    Expanded(child: tile(i)),
                ],
              ),
      ),
    );
  }
}
