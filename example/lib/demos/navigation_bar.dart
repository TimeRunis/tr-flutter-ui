import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class NavigationBarDemo extends StatefulWidget {
  const NavigationBarDemo({super.key});
  @override
  State<NavigationBarDemo> createState() => _NavigationBarDemoState();
}

class _NavigationBarDemoState extends State<NavigationBarDemo> {
  bool vertical = false;
  int index = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      TrSwitch(
        '纵向排列',
        value: vertical,
        onChanged: (v) => setState(() => vertical = v),
      ),
      TrCard(
        padding: EdgeInsets.zero,
        child: TrNavigationBar(
          items: [
            TrDestination('首页', LucideIcons.house),
            TrDestination('收藏', LucideIcons.star),
            TrDestination(
              '设置',
              LucideIcons.settings,
              labelWidget: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  const TrText('设置', autoContrast: false),
                  if (vertical) const TrBadge(1),
                ],
              ),
            ),
          ],
          index: index,
          axis: vertical ? Axis.vertical : Axis.horizontal,
          onChanged: (i) => setState(() => index = i),
        ),
      ),
    ],
  );
}
