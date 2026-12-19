import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class ToastDemo extends StatelessWidget {
  const ToastDemo({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: TrButton(
      '归档项目',
      onPressed: () => showTrToast(
        context,
        '已归档',
        action: SnackBarAction(
          label: '撤销',
          textColor: context.ui.canvas,
          onPressed: () => showTrToast(context, '已撤销'),
        ),
      ),
    ),
  );
}
