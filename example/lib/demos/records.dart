import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class RecordsDemo extends StatefulWidget {
  const RecordsDemo({super.key});
  @override
  State<RecordsDemo> createState() => _RecordsDemoState();
}

class _RecordsDemoState extends State<RecordsDemo> {
  final search = TextEditingController();
  int page = 1;
  bool ascending = false;
  static const pageSize = 3;
  static const records = [
    ('图标', 32),
    ('模板', 18),
    ('插图', 25),
    ('动效', 12),
    ('字体', 6),
    ('照片', 75),
    ('音效', 4),
  ];

  List<(String, int)> get filtered =>
      records.where((r) => r.$1.contains(search.text.trim())).toList()..sort(
        (a, b) => ascending ? a.$2.compareTo(b.$2) : b.$2.compareTo(a.$2),
      );
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = filtered;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        TrSearchField(
          controller: search,
          hint: '搜索名称',
          onChanged: (_) => setState(() => page = 1),
        ),
        TrTable<(String, int)>(
          columns: [
            TrTableColumn('名称', (r) => Text(r.$1)),
            TrTableColumn(
              '数量',
              (r) => Text('${r.$2}'),
              sortable: true,
              numeric: true,
            ),
          ],
          rows: result.skip((page - 1) * pageSize).take(pageSize).toList(),
          empty: const Text('没有匹配的记录'),
          sortColumnIndex: 1,
          sortAscending: ascending,
          onSort: (_, up) => setState(() {
            ascending = up;
            page = 1;
          }),
        ),
        if (result.isNotEmpty)
          TrPagination(
            page: page,
            pageCount: (result.length / pageSize).ceil(),
            onChanged: (v) => setState(() => page = v),
          ),
      ],
    );
  }
}
