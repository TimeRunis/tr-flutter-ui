import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class BadgeDemo extends StatefulWidget {
  const BadgeDemo({super.key});
  @override
  State<BadgeDemo> createState() => _BadgeDemoState();
}

class _BadgeDemoState extends State<BadgeDemo> {
  int count = 8;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Wrap(
        spacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Icon(LucideIcons.inbox),
          TrBadge(count),
          const TrBadge(128),
          const TrBadge(
            3,
            offset: Offset(4, -4),
            child: TrIcon(LucideIcons.bell),
          ),
        ],
      ),
      const SizedBox(height: 12),
      TrButton(
        count == 0 ? '恢复计数' : '清零',
        onPressed: () => setState(() => count = count == 0 ? 8 : 0),
      ),
    ],
  );
}
