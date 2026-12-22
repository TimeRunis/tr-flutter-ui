import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class DateDemo extends StatefulWidget {
  const DateDemo({super.key});
  @override
  State<DateDemo> createState() => _DateDemoState();
}

class _DateDemoState extends State<DateDemo> {
  DateTime? day;

  @override
  Widget build(BuildContext context) => TrDatePicker(
    hintWidget: const Row(
      spacing: 8,
      children: [
        TrText('请选择日期', autoContrast: false),
        TrTag('必填', tone: TrTone.info),
      ],
    ),
    value: day,
    onChanged: (v) => setState(() => day = v),
    format: (d) => '${d.year} 年 ${d.month} 月 ${d.day} 日',
  );
}
