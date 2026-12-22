import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class DividerDemo extends StatelessWidget {
  const DividerDemo({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('基本信息'),
      TrDivider(
        label: '可选',
        labelWidget: const TrTag('可选', tone: TrTone.info),
      ),
      Text('补充说明'),
    ],
  );
}
