import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class GridDemo extends StatelessWidget {
  const GridDemo({super.key});

  @override
  Widget build(BuildContext context) => TrGrid(
    minWidth: 128,
    maxColumns: 3,
    gap: 12,
    children: [
      for (final label in ['概览', '趋势', '统计'])
        TrCard(child: Center(child: Text(label))),
    ],
  );
}
