import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class NoticeDemo extends StatefulWidget {
  const NoticeDemo({super.key});
  @override
  State<NoticeDemo> createState() => _NoticeDemoState();
}

class _NoticeDemoState extends State<NoticeDemo> {
  bool visible = true;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (visible)
        TrNotice(
          '当前为离线模式，仅显示本地数据。',
          messageWidget: const TrText('当前为离线模式，查看本地数据。'),
          onClose: () => setState(() => visible = false),
        )
      else
        TrButton('恢复提示', onPressed: () => setState(() => visible = true)),
      const SizedBox(height: 10),
      const TrNotice('设置已保存', tone: TrTone.success),
      const SizedBox(height: 10),
      const TrNotice('保存失败，请检查网络', tone: TrTone.danger),
    ],
  );
}
