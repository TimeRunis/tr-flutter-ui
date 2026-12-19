import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class AutocompleteDemo extends StatelessWidget {
  const AutocompleteDemo({super.key});

  @override
  Widget build(BuildContext context) => TrAutocomplete<String>(
    hint: '搜索城市',
    optionsBuilder: (input) {
      final query = input.text.trim();
      if (query.isEmpty) return const [];
      return const [
        '上海',
        '上饶',
        '杭州',
        '北京',
        '广州',
        '苏州',
      ].where((name) => name.contains(query));
    },
    onSelected: (name) => showTrToast(context, '已选择$name'),
  );
}
