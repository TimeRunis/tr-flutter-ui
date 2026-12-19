import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class TableDemo extends StatefulWidget {
  const TableDemo({super.key});
  @override
  State<TableDemo> createState() => _TableDemoState();
}

class _TableDemoState extends State<TableDemo> {
  bool ascending = true;
  static const items = [('画板', 0), ('图标', 12), ('模板', 36)];

  @override
  Widget build(BuildContext context) => TrTable<(String, int)>(
    columns: [
      TrColumn('名称', (row) => Text(row.$1)),
      TrColumn('数量', (row) => Text('${row.$2}'), numeric: true, sortable: true),
      TrColumn(
        '状态',
        (row) => row.$2 == 0
            ? const TrTag('缺货')
            : const TrTag('可用', tone: TrTone.success),
      ),
    ],
    rows: ascending ? items : items.reversed.toList(),
    sortColumnIndex: 1,
    sortAscending: ascending,
    onSort: (_, up) => setState(() => ascending = up),
  );
}
