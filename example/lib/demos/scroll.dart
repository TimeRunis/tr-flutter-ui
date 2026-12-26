import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class ScrollDemo extends StatefulWidget {
  const ScrollDemo({super.key});

  @override
  State<ScrollDemo> createState() => _ScrollDemoState();
}

class _ScrollDemoState extends State<ScrollDemo> {
  bool _lazy = true;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: Column(
      children: [
        TrSwitch(
          '懒加载',
          value: _lazy,
          onChanged: (value) => setState(() => _lazy = value),
        ),
        Expanded(
          child: TrListView(
            itemCount: 100,
            itemExtent: 48,
            lazy: _lazy,
            itemBuilder: (_, index) => TrMenuRow(
              '条目 ${index + 1}',
              leading: const Icon(LucideIcons.file, size: 16),
            ),
          ),
        ),
      ],
    ),
  );
}
