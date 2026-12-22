import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class DialogDemo extends StatelessWidget {
  const DialogDemo({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 12,
    alignment: WrapAlignment.center,
    children: [
      TrPanelAnchor(
        builder: (source) => TrButton(
          '编辑名称',
          onPressed: () async {
            final result = await showTrPanel<String>(
              context: source,
              builder: (ctx) => TrPanelDialog(
                '编辑名称',
                TrInput(
                  hint: '输入后回车保存',
                  onSubmitted: (v) => Navigator.pop(ctx, v),
                ),
                titleWidget: const Row(
                  children: [
                    TrIcon(LucideIcons.pencil, size: 18),
                    SizedBox(width: 8),
                    TrText('编辑名称', autoContrast: false),
                    SizedBox(width: 8),
                    TrTag('草稿', tone: TrTone.neutral),
                  ],
                ),
              ),
            );
            if (context.mounted && result != null) {
              showTrToast(context, '已保存为 $result');
            }
          },
        ),
      ),
      TrButton(
        '删除草稿',
        style: TrButtonStyle.secondary,
        onPressed: () async {
          final ok = await showTrConfirm(context, '删除草稿？', '删除后无法恢复。', '删除');
          if (context.mounted && ok) showTrToast(context, '示例草稿已删除');
        },
      ),
    ],
  );
}
