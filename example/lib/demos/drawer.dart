import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class DrawerDemo extends StatelessWidget {
  const DrawerDemo({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: TrButton(
      '打开抽屉',
      icon: LucideIcons.panelRight,
      onPressed: () async {
        final result = await showTrDrawer<String>(
          context,
          title: '排列方式',
          titleWidget: const Row(
            children: [
              TrIcon(LucideIcons.arrowDownAZ, size: 18),
              SizedBox(width: 8),
              TrText('排列方式', autoContrast: false),
            ],
          ),
          builder: (ctx) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in ['按名称', '按创建时间', '按大小'])
                TrMenuRow(option, onTap: () => Navigator.pop(ctx, option)),
            ],
          ),
        );
        if (context.mounted && result != null) {
          showTrToast(context, '已选择$result');
        }
      },
    ),
  );
}
