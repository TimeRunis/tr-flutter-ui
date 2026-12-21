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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      TrRow(
        selected: selected == 0,
        onTap: () => setState(() => selected = 0),
        leading: const _RowIcon(LucideIcons.history),
        title: const Text('最近浏览记录'),
        subtitle: const Text('只保存在这台设备上'),
        trailing: const Icon(LucideIcons.chevronRight, size: 18),
      ),
      TrRow(
        selected: selected == 1,
        onTap: () => setState(() => selected = 1),
        leading: const _RowIcon(LucideIcons.cloud),
        title: const Text('同步状态'),
        subtitle: const Text('上次同步 · 5 分钟前'),
        trailing: const Icon(LucideIcons.chevronRight, size: 18),
      ),
    ],
  );
}

class _RowIcon extends StatelessWidget {
  const _RowIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: context.selectionTint,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, size: 19),
  );
}
