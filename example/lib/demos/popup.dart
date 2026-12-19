import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class PopupDemo extends StatelessWidget {
  const PopupDemo({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: TrPopupMenu<int>(
      items: const {1: '复制', 2: '导出', 3: '删除'},
      disabled: const {3},
      onSelected: (i) => showTrToast(context, i == 1 ? '已选择复制' : '已选择导出'),
    ),
  );
}
