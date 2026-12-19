import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class RangeSliderDemo extends StatefulWidget {
  const RangeSliderDemo({super.key});
  @override
  State<RangeSliderDemo> createState() => _RangeSliderDemoState();
}

class _RangeSliderDemoState extends State<RangeSliderDemo> {
  RangeValues range = const RangeValues(25, 75);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('${range.start.round()} – ${range.end.round()}'),
      TrRangeSlider(
        values: range,
        max: 100,
        divisions: 20,
        onChanged: (v) => setState(() => range = v),
      ),
    ],
  );
}
