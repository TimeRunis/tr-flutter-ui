import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class MultiSelectDemo extends StatefulWidget {
  const MultiSelectDemo({super.key});
  @override
  State<MultiSelectDemo> createState() => _MultiSelectDemoState();
}

class _MultiSelectDemoState extends State<MultiSelectDemo> {
  Set<int> selected = {1};

  @override
  Widget build(BuildContext context) => TrMultiSelect<int>(
    options: const {1: '设计', 2: '开发', 3: '测试', 4: '运维'},
    value: selected,
    maxSelected: 2,
    onChanged: (v) => setState(() => selected = v),
  );
}
