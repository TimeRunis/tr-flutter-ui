import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class BreadcrumbsDemo extends StatelessWidget {
  const BreadcrumbsDemo({super.key});
  static const levels = ['首页', '资源库', '图标'];
  @override
  Widget build(BuildContext context) => TrBreadcrumbs(
    labels: levels,
    onTap: (i) => showTrToast(context, '前往${levels[i]}'),
  );
}
