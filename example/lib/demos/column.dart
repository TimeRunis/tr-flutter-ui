import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class ColumnDemo extends StatelessWidget {
  const ColumnDemo({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 320,
    // 卡片只负责边框和背景，四周留白与行间距都由 TrColumn 提供。
    child: TrCard(
      padding: EdgeInsets.zero,
      child: TrColumn(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TrText('个人设置', variant: TrTextVariant.h4),
          TrRow(
            leading: const TrIcon(LucideIcons.userRound),
            title: const TrText('账户信息', autoContrast: false),
            subtitle: const TrText('个人资料和登录方式', autoContrast: false),
            trailing: TrIcon(LucideIcons.chevronRight, color: context.ui.muted),
            onTap: () => showTrToast(context, '打开账户信息'),
          ),
          TrRow(
            leading: const TrIcon(LucideIcons.bell),
            title: const TrText('通知设置', autoContrast: false),
            subtitle: const TrText('选择接收通知的方式', autoContrast: false),
            trailing: TrIcon(LucideIcons.chevronRight, color: context.ui.muted),
            onTap: () => showTrToast(context, '打开通知设置'),
          ),
        ],
      ),
    ),
  );
}
