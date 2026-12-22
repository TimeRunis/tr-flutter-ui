import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class RadioDemo extends StatefulWidget {
  const RadioDemo({super.key});
  @override
  State<RadioDemo> createState() => _RadioDemoState();
}

class _RadioDemoState extends State<RadioDemo> {
  int mode = 1;

  @override
  Widget build(BuildContext context) => TrRadioGroup<int>(
    options: const {0: '所有人可见', 1: '团队可见', 2: '仅自己可见'},
    value: mode,
    onChanged: (v) => setState(() => mode = v),
    labelBuilder: (value, label) => Row(
      spacing: 8,
      children: [
        TrText(label, autoContrast: false),
        if (value == 1) const TrTag('推荐', tone: TrTone.info),
      ],
    ),
  );
}
