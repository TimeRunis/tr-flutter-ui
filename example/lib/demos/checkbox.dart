import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class CheckboxDemo extends StatefulWidget {
  const CheckboxDemo({super.key});
  @override
  State<CheckboxDemo> createState() => _CheckboxDemoState();
}

class _CheckboxDemoState extends State<CheckboxDemo> {
  bool image = true, file = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TrCheckbox(
        '全选',
        value: image == file ? image : null,
        tristate: true,
        onChanged: (_) => setState(() {
          image = file = !(image && file);
        }),
      ),
      const TrDivider(),
      TrCheckbox(
        '图片',
        value: image,
        onChanged: (v) => setState(() => image = v!),
      ),
      TrCheckbox(
        '文件',
        value: file,
        onChanged: (v) => setState(() => file = v!),
      ),
    ],
  );
}
