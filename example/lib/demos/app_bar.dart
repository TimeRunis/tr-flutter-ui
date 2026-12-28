import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class AppBarDemo extends StatelessWidget {
  const AppBarDemo({super.key});

  @override
  Widget build(BuildContext context) => MediaQuery.removePadding(
    context: context,
    removeTop: true,
    child: SizedBox(
      height: context.trAdaptive.componentSize(56),
      child: TrAppBar.adaptive(
        context,
        '资源库',
        titleWidget: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            const TrIcon(LucideIcons.folderOpen, size: 18),
            const TrText('资源库', autoContrast: false),
            const TrTag('本地', tone: TrTone.success),
          ],
        ),
        leading: TrToolButton(
          LucideIcons.menu,
          '目录',
          () => showTrDrawer<void>(
            context,
            title: '目录',
            fromStart: true,
            builder: (_) => const Text('所有资源'),
          ),
        ),
        actions: [
          TrToolButton(
            LucideIcons.star,
            '收藏',
            () => showTrToast(context, '已收藏'),
          ),
        ],
      ),
    ),
  );
}
