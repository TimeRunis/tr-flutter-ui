import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class ScrollDemo extends StatelessWidget {
  const ScrollDemo({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 240,
    child: TrFastScrollView(
      slivers: [
        SliverList.builder(
          itemCount: 100,
          itemBuilder: (_, i) => TrMenuRow(
            '条目 ${i + 1}',
            leading: const Icon(LucideIcons.file, size: 16),
          ),
        ),
      ],
    ),
  );
}
