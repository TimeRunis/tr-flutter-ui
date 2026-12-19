import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class SelectDemo extends StatefulWidget {
  const SelectDemo({super.key});
  @override
  State<SelectDemo> createState() => _SelectDemoState();
}

class _SelectDemoState extends State<SelectDemo> {
  String? mode;

  @override
  Widget build(BuildContext context) => TrSelect<String>(
    options: const {'light': '浅色', 'dark': '深色', 'system': '跟随系统'},
    hint: '选择外观',
    value: mode,
    onChanged: (v) => setState(() => mode = v),
  );
}
