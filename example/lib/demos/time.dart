import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class TimeDemo extends StatefulWidget {
  const TimeDemo({super.key});
  @override
  State<TimeDemo> createState() => _TimeDemoState();
}

class _TimeDemoState extends State<TimeDemo> {
  TimeOfDay? time = const TimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) =>
      TrTimePicker(value: time, onChanged: (v) => setState(() => time = v));
}
