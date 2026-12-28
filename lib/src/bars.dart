import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';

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
  }) : height = 56;

  /// Creates an app bar whose preferred height follows the current scope.
  ///
  /// Flutter's [PreferredSizeWidget] contract has no build context. This
  /// constructor reads the current adaptive scale before the bar is passed to
  /// [Scaffold].
  factory TrAppBar.adaptive(
    BuildContext context,
    String title, {
    Widget? leading,
    List<Widget> actions = const [],
    bool automaticallyImplyLeading = true,
    Widget? titleWidget,
    double height = 56,
  }) => TrAppBar._(
    title,
    leading: leading,
    actions: actions,
    automaticallyImplyLeading: automaticallyImplyLeading,
    titleWidget: titleWidget,
    height: context.trAdaptive.componentSize(height),
  );

  const TrAppBar._(
    this.title, {
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.titleWidget,
    required this.height,
  });

  final String title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget> actions;
  final bool automaticallyImplyLeading;
  final double height;
  @override
  Size get preferredSize => Size.fromHeight(height);
  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: height,
    leading: leading,
    actions: actions,
    centerTitle: false,
    automaticallyImplyLeading: automaticallyImplyLeading,
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: context.ui.canvas,
    foregroundColor: context.ui.ink,
    titleSpacing: leading == null ? context.trAdaptive.space(16) : 0,
    title: titleWidget == null
        ? TrText(
            title,
            style: context.ui.title,
            overflow: TextOverflow.ellipsis,
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: titleWidget,
          ),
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
    final adaptive = context.trAdaptive;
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
          borderRadius: BorderRadius.circular(adaptive.componentSize(12)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChanged(i),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: adaptive.space(vertical ? 12 : 4),
                vertical: adaptive.space(vertical ? 13 : 8),
              ),
              child: vertical
                  ? Row(
                      spacing: adaptive.space(12),
                      children: [
                        icon,
                        Expanded(child: label),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: adaptive.space(4),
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
        padding: EdgeInsets.all(adaptive.space(6)),
        child: vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                spacing: adaptive.space(4),
                children: [for (int i = 0; i < items.length; i++) tile(i)],
              )
            : Row(
                spacing: adaptive.space(4),
                children: [
                  for (int i = 0; i < items.length; i++)
                    Expanded(child: tile(i)),
                ],
              ),
      ),
    );
  }
}
