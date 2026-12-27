import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class LongTextFieldDemo extends StatefulWidget {
  const LongTextFieldDemo({super.key});

  @override
  State<LongTextFieldDemo> createState() => _LongTextFieldDemoState();
}

class _LongTextFieldDemoState extends State<LongTextFieldDemo> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TrColumn(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TrLongTextField(
        controller: controller,
        label: '内容',
        hint: '输入多段文字，可直接粘贴长内容',
        onChanged: (_) => setState(() {}),
      ),
      TrLongText(controller.text),
    ],
  );
}
