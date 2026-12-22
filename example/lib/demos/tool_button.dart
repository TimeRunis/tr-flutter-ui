import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class ToolButtonDemo extends StatefulWidget {
  const ToolButtonDemo({super.key});
  @override
  State<ToolButtonDemo> createState() => _ToolButtonDemoState();
}

class _ToolButtonDemoState extends State<ToolButtonDemo> {
  bool pinned = false, starred = false;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    children: [
      TrToolButton(
        pinned ? LucideIcons.pinOff : LucideIcons.pin,
        pinned ? '取消置顶' : '置顶',
        () => setState(() => pinned = !pinned),
      ),
      TrToolButton(LucideIcons.star, starred ? '取消星标' : '添加星标', () {
        setState(() => starred = !starred);
        showTrToast(context, starred ? '已添加星标' : '已取消星标');
      }),
      TrToolButton(
        LucideIcons.trash2,
        '删除',
        () => showTrToast(context, '已删除'),
        foregroundColor: context.ui.danger,
      ),
      const TrToolButton(LucideIcons.trash2, '删除', null),
    ],
  );
}
