import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class WindowFrameDemo extends StatefulWidget {
  const WindowFrameDemo({super.key});

  @override
  State<WindowFrameDemo> createState() => _WindowFrameDemoState();
}

class _WindowFrameDemoState extends State<WindowFrameDemo> {
  bool maximized = false;
  bool adaptiveRadius = false;
  int radius = 8;
  String status = '点击最大化或双击标题栏，观察窗口四角。';

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 340,
    child: TrWindowFrame(
      title: '偏好设置',
      titleWidget: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: context.trAdaptive.space(8),
        children: const [
          TrText('偏好设置', autoContrast: false),
          TrTag('示例', tone: TrTone.info),
        ],
      ),
      leading: TrIcon(LucideIcons.settings, size: 15, color: context.accent),
      isMaximized: maximized,
      borderRadius: BorderRadius.circular(radius.toDouble()),
      adaptiveBorderRadius: adaptiveRadius,
      onDragStart: () => setState(() => status = '开始拖动窗口'),
      onMinimize: () => setState(() => status = '最小化窗口'),
      onToggleMaximize: () => setState(() {
        maximized = !maximized;
        status = maximized ? '已最大化，边框和内容均使用直角。' : '已还原，重新使用普通窗口的圆角设置。';
      }),
      onClose: () => setState(() => status = '关闭窗口'),
      child: SingleChildScrollView(
        child: TrColumn(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TrRow(
              title: const TrText('普通窗口圆角'),
              trailing: TrStepper(
                value: radius,
                max: 24,
                step: 2,
                onChanged: (value) => setState(() => radius = value),
              ),
            ),
            TrSwitch(
              '圆角跟随组件缩放',
              value: adaptiveRadius,
              onChanged: (value) => setState(() => adaptiveRadius = value),
            ),
            TrNotice(status),
          ],
        ),
      ),
    ),
  );
}
