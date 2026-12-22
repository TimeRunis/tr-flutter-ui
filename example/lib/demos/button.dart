import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class ButtonDemo extends StatefulWidget {
  const ButtonDemo({super.key});
  @override
  State<ButtonDemo> createState() => _ButtonDemoState();
}

class _ButtonDemoState extends State<ButtonDemo> {
  bool pending = false;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 12,
    alignment: WrapAlignment.center,
    children: [
      TrButton(
        '新建',
        icon: LucideIcons.plus,
        loading: pending,
        onPressed: () async {
          setState(() => pending = true);
          await Future<void>.delayed(const Duration(seconds: 1));
          if (!context.mounted) return;
          setState(() => pending = false);
          showTrToast(context, '已新建草稿');
        },
      ),
      TrButton(
        '取消',
        style: TrButtonStyle.secondary,
        onPressed: () => showTrToast(context, '已取消'),
      ),
      TrButton(
        '了解详情',
        style: TrButtonStyle.ghost,
        onPressed: () => showTrToast(context, '此操作不改变数据'),
      ),
      TrButton(
        '紧凑操作',
        style: TrButtonStyle.ghost,
        compact: true,
        onPressed: () => showTrToast(context, '已执行紧凑操作'),
      ),
      TrButton(
        '自定义文字色',
        foregroundColor: const Color(0xffffde72),
        onPressed: () => showTrToast(context, '已使用自定义文字颜色'),
      ),
      TrButton(
        '状态',
        labelWidget: const Row(
          spacing: 8,
          children: [
            TrText('自动保存', autoContrast: false),
            TrTag('开启', tone: TrTone.success),
          ],
        ),
        style: TrButtonStyle.secondary,
        onPressed: () => showTrToast(context, '自动保存已开启'),
      ),
      TrButton(
        '删除',
        style: TrButtonStyle.danger,
        onPressed: () => showTrConfirm(context, '删除草稿？', '此操作仅用于预览。', '删除'),
      ),
      const TrButton('不可用', onPressed: null),
    ],
  );
}
