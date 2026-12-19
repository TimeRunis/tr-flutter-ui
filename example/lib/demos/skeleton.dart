import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class SkeletonDemo extends StatelessWidget {
  const SkeletonDemo({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: '正在加载',
    child: const Row(
      spacing: 14,
      children: [
        TrSkeleton(width: 44, height: 44, radius: 22),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              TrSkeleton(),
              FractionallySizedBox(widthFactor: .6, child: TrSkeleton()),
            ],
          ),
        ),
      ],
    ),
  );
}
