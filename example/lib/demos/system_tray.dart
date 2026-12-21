import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class SystemTrayDemo extends StatefulWidget {
  const SystemTrayDemo({super.key});

  @override
  State<SystemTrayDemo> createState() => _SystemTrayDemoState();
}

class _SystemTrayDemoState extends State<SystemTrayDemo> {
  String status = '点击右侧托盘图标查看菜单';

  late final items = [
    TrTrayMenuItem(
      label: '打开主窗口',
      onPressed: () => setState(() => status = '打开主窗口'),
    ),
    TrTrayMenuItem(
      label: '检查更新',
      onPressed: () => setState(() => status = '检查更新'),
    ),
    const TrTrayMenuItem.separator(),
    TrTrayMenuItem(
      label: '退出应用',
      onPressed: () => setState(() => status = '退出应用'),
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TrSystemTray(
        iconPath: 'assets/tray.png',
        tooltip: 'TR Flutter UI',
        items: items,
        onError: (error, _) => setState(() => status = '托盘初始化失败：$error'),
      ),
      TrSystemTrayPreview(items: items),
      const SizedBox(height: 12),
      Text(status, style: TextStyle(color: context.ui.muted)),
    ],
  );
}
