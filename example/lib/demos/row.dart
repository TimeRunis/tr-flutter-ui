import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class RowDemo extends StatefulWidget {
  const RowDemo({super.key});

  @override
  State<RowDemo> createState() => _RowDemoState();
}

class _RowDemoState extends State<RowDemo> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => TrColumn(
    // 预览区已有四周留白，保留列的子项间距和每行的内部留白。
    padding: EdgeInsets.zero,
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TrRow(
        selected: selected == 0,
        onTap: () => setState(() => selected = 0),
        leading: const _RowIcon(LucideIcons.history),
        title: const TrText('最近浏览记录', autoContrast: false),
        subtitle: const TrText('只保存在这台设备上', autoContrast: false),
        trailing: const TrIcon(LucideIcons.chevronRight),
      ),
      TrRow(
        selected: selected == 1,
        onTap: () => setState(() => selected = 1),
        leading: const _RowIcon(LucideIcons.cloud),
        title: const TrText('同步状态', autoContrast: false),
        subtitle: const TrText('上次同步 · 5 分钟前', autoContrast: false),
        trailing: const TrIcon(LucideIcons.chevronRight),
      ),
    ],
  );
}

class _RowIcon extends StatelessWidget {
  const _RowIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: context.trAdaptive.componentSize(40),
    height: context.trAdaptive.componentSize(40),
    decoration: BoxDecoration(
      color: context.selectionTint,
      borderRadius: BorderRadius.circular(context.trAdaptive.componentSize(12)),
    ),
    child: TrIcon(icon, size: TrIconSize.h4),
  );
}
