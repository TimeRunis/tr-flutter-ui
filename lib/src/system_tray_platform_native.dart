import 'dart:io';

import 'package:tray_manager/tray_manager.dart';

import 'system_tray_model.dart';

class TrayPlatform {
  TrayIcon? _tray;
  Image? _icon;
  Menu? _menu;
  final List<MenuItem> _items = [];

  Future<void> configure({
    required String iconPath,
    required String tooltip,
    required List<TrTrayMenuItem> items,
  }) async {
    if (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux) return;

    final icon = iconPath.startsWith('data:image/')
        ? Image.fromBase64(iconPath)
        : ImageAsset.fromAsset(iconPath) ?? Image.fromFile(iconPath);
    if (icon == null) throw ArgumentError.value(iconPath, 'iconPath');

    final tray = _tray ??= TrayIcon.create();
    if (tray == null) throw StateError('无法创建系统托盘图标');
    tray
      ..icon = icon
      ..setTooltip(tooltip);

    final menu = Menu.create();
    if (menu == null) throw StateError('无法创建系统托盘菜单');
    final nextItems = <MenuItem>[];
    for (final entry in items) {
      final item = MenuItem.createWithLabelAndType(
        entry.label,
        entry.isSeparator ? MenuItemType.separator : MenuItemType.normal,
      );
      if (item == null) continue;
      if (!entry.isSeparator) {
        item
          ..isEnabled = entry.enabled && entry.onPressed != null
          ..addListener((event) {
            if (event is MenuItemClickedEvent &&
                entry.enabled &&
                entry.onPressed != null) {
              entry.onPressed!();
            }
          });
      }
      menu.addItem(item);
      nextItems.add(item);
    }

    tray
      ..setContextMenu(menu)
      ..setContextMenuTrigger(ContextMenuTrigger.rightClicked)
      ..setVisible(true);
    _disposeMenu();
    _menu = menu;
    _items.addAll(nextItems);
    final previousIcon = _icon;
    _icon = icon;
    previousIcon?.dispose();
  }

  void _disposeMenu() {
    for (final item in _items) {
      item.dispose();
    }
    _items.clear();
    _menu?.dispose();
    _menu = null;
  }

  Future<void> dispose() async {
    _tray?.setVisible(false);
    _tray?.setContextMenu(null);
    _disposeMenu();
    _icon?.dispose();
    _icon = null;
    _tray?.dispose();
    _tray = null;
  }
}
