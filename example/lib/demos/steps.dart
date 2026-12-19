import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class StepsDemo extends StatefulWidget {
  const StepsDemo({super.key});
  @override
  State<StepsDemo> createState() => _StepsDemoState();
}

class _StepsDemoState extends State<StepsDemo> {
  int index = 1;

  @override
  Widget build(BuildContext context) => TrSteps(
    labels: const ['填写', '核对', '完成'],
    current: index,
    onChanged: (i) => setState(() => index = i),
  );
}
