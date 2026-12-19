import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class CarouselDemo extends StatelessWidget {
  const CarouselDemo({super.key});

  @override
  Widget build(BuildContext context) => TrCarousel(
    height: 152,
    children: [
      for (final (i, icon) in [
        LucideIcons.mountain,
        LucideIcons.waves,
        LucideIcons.trees,
      ].indexed)
        ColoredBox(
          color: Color.alphaBlend(
            [
              const Color(0xff899cff),
              const Color(0xff39bcdc),
              const Color(0xff62b782),
            ][i].withValues(alpha: .16),
            context.ui.canvas,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              Icon(icon, size: 36),
              Text(['山川', '海洋', '森林'][i], style: context.ui.title),
            ],
          ),
        ),
    ],
  );
}
