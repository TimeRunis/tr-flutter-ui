import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class LinkDemo extends StatelessWidget {
  const LinkDemo({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: TrColumn(
      mainAxisSize: MainAxisSize.min,
      children: [
        TrLink(
          '查看详情',
          icon: LucideIcons.arrowUpRight,
          onTap: () => showTrSheet<void>(
            context,
            title: '详情',
            builder: (_) => const Text('这里可以展示更多说明。'),
          ),
        ),
        TrLink(
          '面包屑样式',
          underline: false,
          foregroundColor: context.ui.muted,
          onTap: () => showTrToast(context, '打开面包屑样式链接'),
        ),
      ],
    ),
  );
}
