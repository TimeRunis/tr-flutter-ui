import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class InputDemo extends StatefulWidget {
  const InputDemo({super.key});
  @override
  State<InputDemo> createState() => _InputDemoState();
}

class _InputDemoState extends State<InputDemo> {
  final form = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TrInput(
          hint: '显示名称',
          hintWidget: const Row(
            spacing: 6,
            children: [
              TrIcon(LucideIcons.userRound, size: 15),
              TrText('输入显示名称', autoContrast: false),
            ],
          ),
          icon: LucideIcons.userRound,
          validator: (value) =>
              value == null || value.trim().isEmpty ? '请输入显示名称' : null,
        ),
        const SizedBox(height: 12),
        const TrInput(hint: '个人简介（选填）', maxLines: 3),
        const SizedBox(height: 16),
        TrButton(
          '保存',
          onPressed: () {
            if (form.currentState!.validate()) showTrToast(context, '资料已保存');
          },
        ),
      ],
    ),
  );
}
