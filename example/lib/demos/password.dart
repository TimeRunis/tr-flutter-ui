import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class PasswordDemo extends StatefulWidget {
  const PasswordDemo({super.key});
  @override
  State<PasswordDemo> createState() => _PasswordDemoState();
}

class _PasswordDemoState extends State<PasswordDemo> {
  final password = TextEditingController();
  @override
  void dispose() {
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TrPasswordField(
    controller: password,
    onSubmit: () =>
        showTrToast(context, password.text.isEmpty ? '请输入密码' : '仅演示提交操作'),
  );
}
