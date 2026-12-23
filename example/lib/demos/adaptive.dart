import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class AdaptiveDemo extends StatefulWidget {
  const AdaptiveDemo({super.key});

  @override
  State<AdaptiveDemo> createState() => _AdaptiveDemoState();
}

class _AdaptiveDemoState extends State<AdaptiveDemo> {
  double? componentScale;
  double? spacingScale;
  double? textScale;

  @override
  Widget build(BuildContext context) {
    final automatic = context.trAdaptive;
    return TrColumn(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TrText(
          '默认按当前窗口宽度调整组件、间距和文字。分别拖动滑块可覆盖预览区域的自动比例。',
          style: context.ui.caption,
        ),
        TrCard(
          child: TrColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ScaleControl(
                label: '组件',
                value: componentScale ?? automatic.component,
                onChanged: (value) => setState(() => componentScale = value),
              ),
              _ScaleControl(
                label: '间距',
                value: spacingScale ?? automatic.spacing,
                onChanged: (value) => setState(() => spacingScale = value),
              ),
              _ScaleControl(
                label: '文字',
                value: textScale ?? automatic.text,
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
            child: TrColumn(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TrText('自定义区域预览', style: context.ui.title),
                TrRow(
                  leading: const TrIcon(LucideIcons.monitor),
                  title: const TrText('显示设置'),
                  subtitle: const TrText('组件、图标、字体和内边距都应用当前比例'),
                  trailing: const TrIcon(LucideIcons.chevronRight),
                ),
                TrButton('应用设置', icon: LucideIcons.check, onPressed: () {}),
              ],
            ),
          ),
        ),
      ],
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
