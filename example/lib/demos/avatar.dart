import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class AvatarDemo extends StatelessWidget {
  const AvatarDemo({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 16,
    runSpacing: 12,
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Avatar('林', size: 36),
      Avatar('Alex', size: 44),
      Stack(
        children: [
          Avatar('陈一', size: 52),
          Positioned(right: 0, bottom: 0, child: PresenceDot(true)),
        ],
      ),
      Avatar('设计组', size: 52, icon: LucideIcons.users),
    ],
  );
}
