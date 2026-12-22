import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class MenuBarDemo extends StatefulWidget {
  const MenuBarDemo({super.key});

  @override
  State<MenuBarDemo> createState() => _MenuBarDemoState();
}

class _MenuBarDemoState extends State<MenuBarDemo> {
  String status = '选择菜单项，或尝试 Ctrl+N';

  TrMenuBarAction command(
    String label, {
    String? shortcutLabel,
    MenuSerializableShortcut? shortcut,
    Widget? labelWidget,
  }) => TrMenuBarAction(
    label: label,
    labelWidget: labelWidget,
    shortcutLabel: shortcutLabel,
    shortcut: shortcut,
    onPressed: () => setState(() => status = label),
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TrMenuBar(
        menus: [
          TrMenuBarMenu(
            label: '文件',
            labelWidget: const Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                TrIcon(LucideIcons.file, size: 15),
                TrText('文件', autoContrast: false),
              ],
            ),
            items: [
              command(
                '新建窗口',
                shortcutLabel: 'Ctrl+N',
                shortcut: const SingleActivator(
                  LogicalKeyboardKey.keyN,
                  control: true,
                ),
              ),
              command('打开文件', shortcutLabel: 'Ctrl+O'),
              const TrMenuBarAction.separator(),
              command('退出应用', shortcutLabel: 'Alt+F4'),
            ],
          ),
          TrMenuBarMenu(
            label: '编辑',
            items: [
              command('撤销', shortcutLabel: 'Ctrl+Z'),
              command('重做', shortcutLabel: 'Ctrl+Y'),
              const TrMenuBarAction.separator(),
              command(
                '首选项',
                labelWidget: const Row(
                  spacing: 8,
                  children: [
                    TrIcon(LucideIcons.settings, size: 16),
                    TrText('首选项', autoContrast: false),
                    TrTag('常用', tone: TrTone.info),
                  ],
                ),
              ),
            ],
          ),
          TrMenuBarMenu(label: '帮助', items: [command('查看帮助'), command('关于')]),
        ],
      ),
      Padding(
        padding: const EdgeInsets.all(18),
        child: Text(status, style: TextStyle(color: context.ui.muted)),
      ),
    ],
  );
}
