import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class BackToTopDemo extends StatefulWidget {
  const BackToTopDemo({super.key});

  @override
  State<BackToTopDemo> createState() => _BackToTopDemoState();
}

class _BackToTopDemoState extends State<BackToTopDemo> {
  final controller = ScrollController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: TrBackToTop(
      controller: controller,
      threshold: 120,
      child: TrFastScrollView(
        controller: controller,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(8),
            sliver: SliverList.builder(
              itemCount: 32,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: TrRow(
                  title: TrText('最近浏览项目 ${index + 1}', autoContrast: false),
                  leading: const TrIcon(LucideIcons.file, size: 16),
                  minHeight: 48,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
