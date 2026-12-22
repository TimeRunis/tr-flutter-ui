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
    optionsViewBuilder: (context, onSelected, options) => Align(
      alignment: Alignment.topLeft,
      child: Material(
        color: context.ui.canvas,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 220),
          child: ListView(
            padding: const EdgeInsets.all(4),
            shrinkWrap: true,
            children: [
              for (final option in options)
                TrMenuRow(
                  option,
                  leading: const TrIcon(LucideIcons.mapPin, size: 16),
                  onTap: () => onSelected(option),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
