import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class FiltersDemo extends StatefulWidget {
  const FiltersDemo({super.key});
  @override
  State<FiltersDemo> createState() => _FiltersDemoState();
}

class _FiltersDemoState extends State<FiltersDemo> {
  int index = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 220,
    child: FloatingFilters(
      const [
        FilterTab('全部', LucideIcons.inbox),
        FilterTab('待办', LucideIcons.clock, badge: 3),
        FilterTab('完成', LucideIcons.check),
      ],
      index,
      (i) => setState(() => index = i),
      glass: true,
      pageBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 72),
        child: Center(child: Text(['全部 12 个项目', '3 个待办项目', '5 个已完成项目'][i])),
      ),
    ),
  );
}
