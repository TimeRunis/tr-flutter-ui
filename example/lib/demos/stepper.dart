import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class StepperDemo extends StatefulWidget {
  const StepperDemo({super.key});
  @override
  State<StepperDemo> createState() => _StepperDemoState();
}

class _StepperDemoState extends State<StepperDemo> {
  int n = 3;

  @override
  Widget build(BuildContext context) => Center(
    child: TrStepper(
      label: '数量',
      value: n,
      min: 1,
      max: 10,
      onChanged: (v) => setState(() => n = v),
    ),
  );
}
