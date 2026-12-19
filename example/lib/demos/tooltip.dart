import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class TooltipDemo extends StatelessWidget {
  const TooltipDemo({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: TrTooltip(
      '每 5 分钟自动保存一次',
      child: TrTag('自动保存', icon: LucideIcons.info),
    ),
  );
}
