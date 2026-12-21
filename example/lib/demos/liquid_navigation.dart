import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class LiquidNavigationDemo extends StatefulWidget {
  const LiquidNavigationDemo({super.key});

  @override
  State<LiquidNavigationDemo> createState() => _LiquidNavigationDemoState();
}

class _LiquidNavigationDemoState extends State<LiquidNavigationDemo> {
  static const _labels = ['发现', '关注', '搜索', '设置'];
  int index = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 230,
    child: Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff2e6fd8), Color(0xff8f5bd8), Color(0xffffb45e)],
              ),
            ),
          ),
        ),
        Center(
          child: TrText(
            '当前页面：${_labels[index]}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: TrLiquidGlassNavigationBar(
            items: const [
              TrDestination('发现', LucideIcons.compass),
              TrDestination('关注', LucideIcons.users),
              TrDestination('搜索', LucideIcons.search),
              TrDestination('设置', LucideIcons.settings),
            ],
            index: index,
            onChanged: (next) => setState(() => index = next),
          ),
        ),
      ],
    ),
  );
}
