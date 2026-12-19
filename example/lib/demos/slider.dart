import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class SliderDemo extends StatefulWidget {
  const SliderDemo({super.key});
  @override
  State<SliderDemo> createState() => _SliderDemoState();
}

class _SliderDemoState extends State<SliderDemo> {
  double duration = 400;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('过渡时长  ${duration.round()} ms'),
      TrSlider(
        value: duration,
        min: 100,
        max: 1000,
        divisions: 18,
        label: '${duration.round()} ms',
        onChanged: (v) => setState(() => duration = v),
        onChangeEnd: (v) => showTrToast(context, '已选择 ${v.round()} ms'),
      ),
    ],
  );
}
