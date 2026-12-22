import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class WindowFrameDemo extends StatefulWidget {
  const WindowFrameDemo({super.key});

  @override
  State<WindowFrameDemo> createState() => _WindowFrameDemoState();
}

class _WindowFrameDemoState extends State<WindowFrameDemo> {
  bool maximized = false;
  String status = '窗口可拖动，标题栏按钮通过回调连接宿主窗口';

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: TrWindowFrame(
      title: '偏好设置',
      titleWidget: const Row(
        children: [
          TrIcon(LucideIcons.settings, size: 15),
          SizedBox(width: 8),
          TrText('偏好设置', autoContrast: false),
          SizedBox(width: 8),
          TrTag('示例', tone: TrTone.info),
        ],
      ),
      leading: Icon(LucideIcons.settings, size: 15, color: context.accent),
      isMaximized: maximized,
      onDragStart: () => setState(() => status = '开始拖动窗口'),
      onMinimize: () => setState(() => status = '最小化窗口'),
      onToggleMaximize: () => setState(() {
        maximized = !maximized;
        status = maximized ? '最大化窗口' : '还原窗口';
      }),
      onClose: () => setState(() => status = '关闭窗口'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('窗口外观', style: context.ui.title),
            const SizedBox(height: 8),
            Text(
              '自绘标题栏与窗口边框可以沿用应用主题。窗口拖动和系统操作由宿主回调处理。',
              style: TextStyle(color: context.ui.muted, height: 1.5),
            ),
            const SizedBox(height: 12),
            TrNotice(status),
          ],
        ),
      ),
    ),
  );
}
