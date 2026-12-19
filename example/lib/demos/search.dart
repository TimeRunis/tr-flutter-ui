import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class SearchDemo extends StatefulWidget {
  const SearchDemo({super.key});
  @override
  State<SearchDemo> createState() => _SearchDemoState();
}

class _SearchDemoState extends State<SearchDemo> {
  final query = TextEditingController();
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TrSearchField(controller: query, hint: '搜索项目'),
      const SizedBox(height: 14),
      ListenableBuilder(
        listenable: query,
        builder: (context, _) {
          final names = [
            '产品设计',
            '开发工具',
            '林夏',
          ].where((s) => s.contains(query.text.trim()));
          return Text(
            names.isEmpty ? '没有匹配的项目' : names.join('  ·  '),
            style: context.ui.caption,
          );
        },
      ),
    ],
  );
}
