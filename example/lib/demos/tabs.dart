import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class TabsDemo extends StatefulWidget {
  const TabsDemo({super.key});
  @override
  State<TabsDemo> createState() => _TabsDemoState();
}

class _TabsDemoState extends State<TabsDemo> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TrTabs(
        const ['全部', '待办', '完成'],
        tab,
        (i) => setState(() => tab = i),
        labelWidgets: const [
          TrText('全部', autoContrast: false),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [TrText('待办', autoContrast: false), TrBadge(2)],
          ),
          TrText('完成', autoContrast: false),
        ],
      ),
      const SizedBox(height: 16),
      Text(['共 8 个项目', '2 个待办项目', '3 个已完成项目'][tab], style: context.ui.caption),
    ],
  );
}
