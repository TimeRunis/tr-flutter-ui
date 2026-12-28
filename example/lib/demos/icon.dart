import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class IconDemo extends StatelessWidget {
  const IconDemo({super.key});

  static const _sizes = [
    TrIconSize.h1,
    TrIconSize.h2,
    TrIconSize.h3,
    TrIconSize.h4,
    TrIconSize.h5,
    TrIconSize.h6,
  ];

  @override
  Widget build(BuildContext context) => TrColumn(
    padding: EdgeInsets.zero,
    mainAxisSize: MainAxisSize.min,
    spacing: 18,
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: context.trAdaptive.space(20),
        runSpacing: context.trAdaptive.space(12),
        children: [
          for (final (index, size) in _sizes.indexed)
            TrColumn(
              padding: EdgeInsets.zero,
              spacing: 6,
              mainAxisSize: MainAxisSize.min,
              children: [
                TrIcon(LucideIcons.house, size: size),
                TrText('H${index + 1}', variant: TrTextVariant.caption),
              ],
            ),
        ],
      ),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: context.trAdaptive.space(12),
        runSpacing: context.trAdaptive.space(8),
        children: [
          TrIcon(LucideIcons.circleCheck, color: context.ui.success),
          TrIcon(LucideIcons.circleAlert, color: context.ui.danger),
          TrIcon(LucideIcons.star, color: context.accent, size: 22),
          const TrIcon(LucideIcons.lockKeyhole, size: 26, adaptiveSize: false),
        ],
      ),
      const TrText(
        '默认使用 H5。预设和自定义尺寸都会自适应，锁形图标固定为 26 逻辑像素。',
        variant: TrTextVariant.caption,
        textAlign: TextAlign.center,
      ),
    ],
  );
}
