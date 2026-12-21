import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class LoginDemo extends StatefulWidget {
  const LoginDemo({super.key});
  @override
  State<LoginDemo> createState() => _LoginDemoState();
}

class _LoginDemoState extends State<LoginDemo> {
  final user = TextEditingController(), password = TextEditingController();
  bool waiting = false;
  String? error;
  Future<void> submit() async {
    if (waiting) return;
    if (user.text.trim().isEmpty || password.text.isEmpty) {
      setState(() => error = '请填写账号和密码');
      return;
    }
    setState(() {
      waiting = true;
      error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    password.clear();
    setState(() => waiting = false);
    showTrToast(context, '演示完成，未连接服务器');
  }

  @override
  void dispose() {
    user.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Icon(LucideIcons.lockKeyhole, size: 38)),
          const SizedBox(height: 16),
          Text('欢迎回来', style: context.ui.heading, textAlign: TextAlign.center),
          const SizedBox(height: 28),
          TrInput(
            hint: '账号',
            enabled: !waiting,
            controller: user,
            icon: LucideIcons.userRound,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TrPasswordField(
            controller: password,
            onSubmit: submit,
            enabled: !waiting,
          ),
          const SizedBox(height: 20),
          TrButton('登录', onPressed: submit, loading: waiting),
          if (error != null) TrErrorLine(error!),
        ],
      ),
    ),
  );
}
