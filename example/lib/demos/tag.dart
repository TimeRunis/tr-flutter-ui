import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class TagDemo extends StatelessWidget {
  const TagDemo({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 10,
    runSpacing: 10,
    alignment: WrapAlignment.center,
    children: [
      TrTag('草稿'),
      TrTag('同步中', tone: TrTone.info, icon: LucideIcons.refreshCw),
      TrTag('已完成', tone: TrTone.success, icon: LucideIcons.check),
      TrTag('失败', tone: TrTone.danger, icon: LucideIcons.circleAlert),
    ],
  );
}
