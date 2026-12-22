import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class IconDemo extends StatelessWidget {
  const IconDemo({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 18,
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 20,
        children: const [
          TrIcon(LucideIcons.house, size: 16),
          TrIcon(LucideIcons.folder, size: 18),
          TrIcon(LucideIcons.image, size: 22),
          TrIcon(LucideIcons.settings, size: 26),
        ],
      ),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          TrIcon(LucideIcons.circleCheck, color: context.ui.success),
          TrIcon(LucideIcons.circleAlert, color: context.ui.danger),
          TrIcon(LucideIcons.star, color: context.accent, size: 22),
        ],
      ),
      TrText('图标默认 18px，并继承附近的图标颜色。', style: context.ui.caption),
    ],
  );
}
