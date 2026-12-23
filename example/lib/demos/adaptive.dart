import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class AdaptiveDemo extends StatefulWidget {
  const AdaptiveDemo({super.key});

  @override
  State<AdaptiveDemo> createState() => _AdaptiveDemoState();
}

class _AdaptiveDemoState extends State<AdaptiveDemo> {
  double previewWidth = 360;
  double? componentScale;
  double? spacingScale;
  double? textScale;

  @override
  Widget build(BuildContext context) {
    final automatic = TrAdaptiveScale.forWidth(previewWidth);
    return TrColumn(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TrText(
          '拖动视图宽度滑块，直接观察框架默认自适应。下面的预览不使用固定倍率作用域。',
          style: context.ui.caption,
        ),
        TrCard(
          child: TrColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TrRow(
                title: const TrText('模拟视图宽度'),
                trailing: TrText('${previewWidth.round()} px'),
                padding: EdgeInsets.zero,
                minHeight: 0,
              ),
              TrSlider(
                value: previewWidth,
                min: 360,
                max: 1920,
                onChanged: (value) => setState(() => previewWidth = value),
              ),
              TrText(
                '组件 ${(automatic.component * 100).round()}% · 间距 ${(automatic.spacing * 100).round()}% · 文字 ${(automatic.text * 100).round()}%',
                style: context.ui.caption,
              ),
            ],
          ),
        ),
        _AdaptiveViewport(
          width: previewWidth,
          child: TrCard(
            child: TrColumn(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TrText('默认自适应预览', style: context.ui.title),
                TrRow(
                  leading: const TrIcon(LucideIcons.monitor),
                  title: const TrText('显示设置'),
                  subtitle: const TrText('当前组件、图标、字体和内边距均由窗口宽度自动计算'),
                  trailing: const TrIcon(LucideIcons.chevronRight),
                ),
                TrButton('应用设置', icon: LucideIcons.check, onPressed: () {}),
              ],
            ),
          ),
        ),
        TrCard(
          child: TrColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TrText('局部固定倍率', style: context.ui.title),
              TrText(
                '用于需要保持固定密度的区域。省略某项时，该项仍然跟随窗口宽度。',
                style: context.ui.caption,
              ),
              _ScaleControl(
                label: '组件',
                value: componentScale ?? context.trAdaptive.component,
                onChanged: (value) => setState(() => componentScale = value),
              ),
              _ScaleControl(
                label: '间距',
                value: spacingScale ?? context.trAdaptive.spacing,
                onChanged: (value) => setState(() => spacingScale = value),
              ),
              _ScaleControl(
                label: '文字',
                value: textScale ?? context.trAdaptive.text,
                onChanged: (value) => setState(() => textScale = value),
              ),
              TrLink(
                '恢复窗口自适应',
                onTap: () => setState(() {
                  componentScale = null;
                  spacingScale = null;
                  textScale = null;
                }),
              ),
            ],
          ),
        ),
        TrAdaptiveScope(
          componentScale: componentScale,
          spacingScale: spacingScale,
          textScale: textScale,
          child: TrCard(
            child: TrRow(
              leading: const TrIcon(LucideIcons.slidersHorizontal),
              title: const TrText('固定倍率预览'),
              subtitle: const TrText('此区域使用上面的局部覆盖设置'),
              trailing: const TrButton('保存', onPressed: null, compact: true),
            ),
          ),
        ),
      ],
    );
  }
}

class _AdaptiveViewport extends StatelessWidget {
  const _AdaptiveViewport({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final previewWidth = width.clamp(320.0, 640.0).toDouble();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: previewWidth,
        child: MediaQuery(
          data: media.copyWith(size: Size(width, media.size.height)),
          child: child,
        ),
      ),
    );
  }
}

class _ScaleControl extends StatelessWidget {
  const _ScaleControl({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => TrColumn(
    spacing: 4,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TrRow(
        title: TrText(label),
        trailing: TrText('${(value * 100).round()}%'),
        padding: EdgeInsets.zero,
        minHeight: 0,
      ),
      TrSlider(
        value: value.clamp(.7, 1.3),
        min: .7,
        max: 1.3,
        onChanged: onChanged,
      ),
    ],
  );
}
