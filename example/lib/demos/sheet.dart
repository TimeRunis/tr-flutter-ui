import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class SheetDemo extends StatelessWidget {
  const SheetDemo({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: TrButton(
      '选择格式',
      icon: LucideIcons.download,
      onPressed: () async {
        final format = await showTrSheet<String>(
          context,
          title: '导出格式',
          titleWidget: const Row(
            children: [
              TrIcon(LucideIcons.fileDown, size: 18),
              SizedBox(width: 8),
              TrText('导出格式', autoContrast: false),
              SizedBox(width: 8),
              TrTag('3 种', tone: TrTone.neutral),
            ],
          ),
          builder: (ctx) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final name in ['PDF', 'PNG', 'SVG'])
                TrMenuRow(name, onTap: () => Navigator.pop(ctx, name)),
            ],
          ),
        );
        if (context.mounted && format != null) {
          showTrToast(context, '已选择 $format');
        }
      },
    ),
  );
}
