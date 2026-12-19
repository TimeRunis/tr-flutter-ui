import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class DateRangeDemo extends StatefulWidget {
  const DateRangeDemo({super.key});
  @override
  State<DateRangeDemo> createState() => _DateRangeDemoState();
}

class _DateRangeDemoState extends State<DateRangeDemo> {
  DateTimeRange? range;

  @override
  Widget build(BuildContext context) => TrDateRangePicker(
    value: range,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    onChanged: (v) => setState(() => range = v),
  );
}
