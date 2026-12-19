import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class TimelineDemo extends StatelessWidget {
  const TimelineDemo({super.key});

  @override
  Widget build(BuildContext context) => const TrTimeline(
    current: 1,
    children: [Text('09:00   提交申请'), Text('10:30   审核中'), Text('等待完成')],
  );
}
