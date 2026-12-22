import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class EmptyDemo extends StatefulWidget {
  const EmptyDemo({super.key});
  @override
  State<EmptyDemo> createState() => _EmptyDemoState();
}

class _EmptyDemoState extends State<EmptyDemo> {
  bool failed = false;

  @override
  Widget build(BuildContext context) => failed
      ? TrErrorLine('暂时无法连接', retry: () => setState(() => failed = false))
      : TrEmptyView(
          '暂无数据',
          hint: '新建项目后将在这里显示',
          titleWidget: const TrText('这里可以放置自定义空状态标题'),
          hintWidget: const TrTag('等待内容', tone: TrTone.info),
          icon: LucideIcons.inbox,
          action: TrButton(
            '模拟连接失败',
            style: TrButtonStyle.secondary,
            onPressed: () => setState(() => failed = true),
          ),
        );
}
