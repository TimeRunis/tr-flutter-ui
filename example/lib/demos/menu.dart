import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class MenuDemo extends StatelessWidget {
  const MenuDemo({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TrMenuRow(
        '个人资料',
        titleWidget: const TrText('个人资料 · 自定义标题'),
        leading: const Icon(LucideIcons.userRound, size: 18),
        trailing: const Icon(LucideIcons.chevronRight, size: 16),
        onTap: () => showTrToast(context, '打开个人资料'),
      ),
      const TrDivider(),
      TrMenuRow(
        '退出登录',
        destructive: true,
        leading: const Icon(LucideIcons.logOut, size: 18),
        onTap: () => showTrConfirm(context, '退出登录？', '再次使用时需要重新登录。', '退出'),
      ),
    ],
  );
}
