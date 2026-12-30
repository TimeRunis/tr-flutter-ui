import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'layout.dart';
import 'theme.dart';
import 'display.dart';
import 'text.dart';

/// A desktop window surface with a drawn title bar, outline and caption buttons.
///
/// Connect the callbacks to the window APIs provided by the host application.
/// The frame keeps those platform operations outside the visual component.
class TrWindowFrame extends StatelessWidget {
  const TrWindowFrame({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.actions = const [],
    this.isMaximized = false,
    this.onDragStart,
    this.onMinimize,
    this.onToggleMaximize,
    this.onClose,
    this.titleBarHeight = 42,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.adaptiveBorderRadius = false,
    this.titleWidget,
  }) : assert(titleBarHeight >= 36);

  final String title;
  final Widget? titleWidget;
  final Widget child;
  final Widget? leading;
  final List<Widget> actions;

  /// Set from the host's window state. Maximized frames always have square
  /// corners. Restoring the window reapplies [borderRadius].
  final bool isMaximized;
  final VoidCallback? onDragStart;
  final VoidCallback? onMinimize;
  final VoidCallback? onToggleMaximize;
  final VoidCallback? onClose;
  final double titleBarHeight;

  /// Restored window outline and clip, in Flutter logical pixels.
  /// Match the host's native corners or pass [BorderRadius.zero] for square ones.
  final BorderRadiusGeometry borderRadius;

  /// Opt in to scaling the restored radius with the component scale.
  /// Title bar controls remain adaptive independently of this setting.
  final bool adaptiveBorderRadius;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final adaptive = context.trAdaptive;
    final titleBarHeight = adaptive.componentSize(this.titleBarHeight);
    final radius = isMaximized
        ? BorderRadius.zero
        : adaptiveBorderRadius
        ? borderRadius * adaptive.component
        : borderRadius;
    // Keep ink above the frame's painted background, including when the
    // window itself is mounted outside the page's Scaffold.
    final content = ClipRRect(
      borderRadius: radius,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          spacing: 0,
          children: [
            SizedBox(
              height: titleBarHeight,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: onDragStart == null
                          ? null
                          : (_) => onDragStart!(),
                      onDoubleTap: onToggleMaximize,
                      child: MouseRegion(
                        cursor: onDragStart == null
                            ? MouseCursor.defer
                            : SystemMouseCursors.move,
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: adaptive.space(14),
                          ),
                          child: Row(
                            children: [
                              if (leading != null) ...[
                                leading!,
                                SizedBox(width: adaptive.space(9)),
                              ],
                              Expanded(
                                child: DefaultTextStyle.merge(
                                  style: TextStyle(
                                    color: ui.ink,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    decoration: TextDecoration.none,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  child: titleWidget == null
                                      ? TrText(title)
                                      : FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          child: titleWidget,
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (final action in actions) action,
                  _WindowCaptionButton(
                    icon: LucideIcons.minus,
                    tooltip: '最小化',
                    onPressed: onMinimize,
                    height: titleBarHeight,
                  ),
                  _WindowCaptionButton(
                    icon: isMaximized ? LucideIcons.copy : LucideIcons.square,
                    tooltip: isMaximized ? '还原' : '最大化',
                    onPressed: onToggleMaximize,
                    height: titleBarHeight,
                  ),
                  _WindowCaptionButton(
                    icon: LucideIcons.x,
                    tooltip: '关闭',
                    onPressed: onClose,
                    close: true,
                    height: titleBarHeight,
                  ),
                ],
              ),
            ),
            const TrDivider(spacing: 0, horizontalInset: 0),
            Expanded(child: child),
          ],
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ui.canvas,
        border: Border.all(color: ui.line),
        borderRadius: radius,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 18),
        ],
      ),
      child: content,
    );
  }
}

class _WindowCaptionButton extends StatelessWidget {
  const _WindowCaptionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.height,
    this.close = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double height;
  final bool close;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final adaptive = context.trAdaptive;
    final width = adaptive.componentSize(46);
    return SizedBox(
      width: width,
      height: height,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: TrIcon(icon, size: 15),
        constraints: BoxConstraints.tightFor(width: width, height: height),
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(width, height)),
          maximumSize: WidgetStatePropertyAll(Size(width, height)),
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return ui.muted;
            if (close && states.contains(WidgetState.hovered)) {
              return Colors.white;
            }
            return ui.ink;
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (close && states.contains(WidgetState.hovered)) return ui.danger;
            if (states.contains(WidgetState.hovered)) {
              return ui.soft.withValues(alpha: .72);
            }
            return Colors.transparent;
          }),
          shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        ),
      ),
    );
  }
}

/// One selectable item in a [TrMenuBar] drop-down.
class TrMenuBarAction {
  const TrMenuBarAction({
    required this.label,
    this.onPressed,
    this.shortcut,
    this.shortcutLabel,
    this.icon,
    this.labelWidget,
    this.destructive = false,
  }) : isSeparator = false;

  const TrMenuBarAction.separator()
    : label = '',
      onPressed = null,
      shortcut = null,
      shortcutLabel = null,
      icon = null,
      labelWidget = null,
      destructive = false,
      isSeparator = true;

  final String label;
  final VoidCallback? onPressed;
  final MenuSerializableShortcut? shortcut;
  final String? shortcutLabel;
  final IconData? icon;
  final Widget? labelWidget;
  final bool destructive;
  final bool isSeparator;
}

/// A top-level menu in a [TrMenuBar].
class TrMenuBarMenu {
  const TrMenuBarMenu({
    required this.label,
    required this.items,
    this.labelWidget,
  });

  final String label;
  final Widget? labelWidget;
  final List<TrMenuBarAction> items;
}

/// A desktop menu bar with keyboard navigation and optional shortcut labels.
class TrMenuBar extends StatelessWidget {
  const TrMenuBar({super.key, required this.menus});

  final List<TrMenuBarMenu> menus;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final adaptive = context.trAdaptive;
    return Container(
      decoration: BoxDecoration(
        color: ui.panel,
        border: Border(bottom: BorderSide(color: ui.line)),
      ),
      child: MenuBar(
        style: MenuStyle(
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(0),
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: adaptive.space(8),
              vertical: adaptive.space(4),
            ),
          ),
          shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        ),
        children: [
          for (final menu in menus)
            SubmenuButton(
              animated: true,
              menuStyle: MenuStyle(
                backgroundColor: WidgetStatePropertyAll(ui.canvas),
                shadowColor: const WidgetStatePropertyAll(Colors.black26),
                elevation: const WidgetStatePropertyAll(4),
                padding: WidgetStatePropertyAll(
                  EdgeInsets.all(adaptive.space(4)),
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    side: BorderSide(color: ui.line),
                    borderRadius: BorderRadius.circular(
                      adaptive.componentSize(14),
                    ),
                  ),
                ),
              ),
              style: ButtonStyle(
                minimumSize: WidgetStatePropertyAll(
                  Size(0, adaptive.componentSize(34)),
                ),
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: adaptive.space(10)),
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      adaptive.componentSize(8),
                    ),
                  ),
                ),
                textStyle: WidgetStatePropertyAll(
                  TextStyle(color: ui.ink, fontSize: 13),
                ),
              ),
              menuChildren: [
                for (final action in menu.items)
                  if (action.isSeparator)
                    const TrDivider(spacing: 4, horizontalInset: 12)
                  else
                    Padding(
                      padding: EdgeInsets.all(adaptive.space(4)),
                      child: MenuItemButton(
                        onPressed: action.onPressed,
                        shortcut: action.shortcut,
                        leadingIcon: action.icon == null
                            ? SizedBox(width: adaptive.componentSize(16))
                            : TrIcon(
                                action.icon,
                                size: 16,
                                color: action.destructive ? ui.danger : null,
                              ),
                        style: ButtonStyle(
                          minimumSize: WidgetStatePropertyAll(
                            Size(
                              adaptive.componentSize(216),
                              adaptive.componentSize(40),
                            ),
                          ),
                          padding: WidgetStatePropertyAll(
                            EdgeInsets.symmetric(
                              horizontal: adaptive.space(12),
                            ),
                          ),
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                adaptive.componentSize(9),
                              ),
                            ),
                          ),
                          foregroundColor: WidgetStatePropertyAll(
                            action.destructive ? ui.danger : ui.ink,
                          ),
                        ),
                        child: SizedBox(
                          width: adaptive.componentSize(178),
                          child: Row(
                            children: [
                              Expanded(
                                child:
                                    action.labelWidget ??
                                    TrText(
                                      action.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      autoContrast: false,
                                    ),
                              ),
                              if (action.shortcutLabel case final label?)
                                TrText(
                                  label,
                                  style: TextStyle(
                                    color: ui.muted,
                                    fontSize: 12,
                                  ),
                                  autoContrast: false,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
              ],
              child:
                  menu.labelWidget ?? TrText(menu.label, autoContrast: false),
            ),
        ],
      ),
    );
  }
}
