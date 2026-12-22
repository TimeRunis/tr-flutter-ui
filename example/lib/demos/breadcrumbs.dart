import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class BreadcrumbsDemo extends StatelessWidget {
  const BreadcrumbsDemo({super.key});
  static const levels = ['首页', '资源库', '图标'];
  @override
  Widget build(BuildContext context) => TrBreadcrumbs(
    labels: levels,
    labelWidgets: const [
      TrText('首页', autoContrast: false),
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [TrIcon(LucideIcons.folder, size: 14), TrText('资源库')],
      ),
      TrText('图标', autoContrast: false),
    ],
    onTap: (i) => showTrToast(context, '前往${levels[i]}'),
  );
}
