import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class CardDemo extends StatefulWidget {
  const CardDemo({super.key});
  @override
  State<CardDemo> createState() => _CardDemoState();
}

class _CardDemoState extends State<CardDemo> {
  bool selected = false;

  @override
  Widget build(BuildContext context) => TrCard(
    selected: selected,
    onTap: () => setState(() => selected = !selected),
    child: Row(
      children: [
        const TrAvatar('产品设计', icon: LucideIcons.layers),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('产品设计', style: context.ui.title),
              Text('12 位成员', style: context.ui.caption),
            ],
          ),
        ),
        Icon(selected ? LucideIcons.circleCheck : LucideIcons.circle, size: 18),
      ],
    ),
  );
}
