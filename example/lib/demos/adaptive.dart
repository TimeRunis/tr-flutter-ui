import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class AdaptiveDemo extends StatefulWidget {
  const AdaptiveDemo({super.key});

  @override
  State<AdaptiveDemo> createState() => _AdaptiveDemoState();
}

class _AdaptiveDemoState extends State<AdaptiveDemo> {
  static const minimumPreviewWidth = 220.0;
  double previewWidth = minimumPreviewWidth;
  double? componentScale;
  double? iconScale;
  double? spacingScale;
  double? textScale;
  double? lineHeightScale;
  double? letterSpacingScale;
  bool adaptiveEnabled = true;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final availableWidth = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : 640.0;
      final minimumWidth = availableWidth < minimumPreviewWidth
          ? availableWidth
          : minimumPreviewWidth;
      final simulatedWidth = previewWidth.clamp(minimumWidth, availableWidth);
      final automatic = TrAdaptiveScale.forWidth(simulatedWidth);
      return TrColumn(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TrText(
            '拖动视图宽度滑块，直接观察框架默认自适应。模拟宽度始终限制在当前预览区域内。',
            style: context.ui.caption,
          ),
          TrCard(
            child: TrColumn(
              padding: EdgeInsets.zero,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TrRow(
                  title: const TrText('模拟视图宽度'),
                  trailing: TrText('${simulatedWidth.round()} px'),
                  padding: EdgeInsets.zero,
                  minHeight: 0,
                ),
                TrSlider(
                  value: simulatedWidth,
                  min: minimumWidth,
                  max: availableWidth,
                  onChanged: (value) => setState(() => previewWidth = value),
                ),
                TrText(
                  '可用区域 ${availableWidth.round()} px · 下限 ${minimumWidth.round()} px',
                  style: context.ui.caption,
                ),
              ],
            ),
          ),
          _AdaptiveViewport(
            width: simulatedWidth,
            child: TrCard(
              child: TrColumn(
                padding: EdgeInsets.zero,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TrText('默认自适应预览', style: context.ui.title),
                  TrRow(
                    leading: const TrIcon(LucideIcons.monitor),
                    title: const TrText('显示设置'),
                    subtitle: const TrText('组件、图标、字体和内边距由窗口宽度自动计算'),
                    trailing: const TrIcon(LucideIcons.chevronRight),
                  ),
                  TrButton('应用设置', icon: LucideIcons.check, onPressed: () {}),
                  TrDivider(label: '默认比例'),
                  _ScaleBar(label: '组件大小', scale: automatic.component),
                  _ScaleBar(label: '图标大小', scale: automatic.icon),
                  _ScaleBar(label: '间距大小', scale: automatic.spacing),
                  _ScaleBar(label: '文字大小', scale: automatic.text),
                  _ScaleBar(label: '行高倍率', scale: automatic.lineHeight),
                ],
              ),
            ),
          ),
          TrCard(
            child: TrColumn(
              padding: EdgeInsets.zero,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TrText('局部固定倍率', style: context.ui.title),
                TrText('可分别覆盖每一类比例，或关闭此区域的自适应。', style: context.ui.caption),
                TrSwitch(
                  '启用自适应',
                  value: adaptiveEnabled,
                  onChanged: (value) => setState(() => adaptiveEnabled = value),
                ),
                _ScaleControl(
                  label: '组件',
                  value: componentScale ?? context.trAdaptive.component,
                  onChanged: (value) => setState(() => componentScale = value),
                ),
                _ScaleControl(
                  label: '图标',
                  value: iconScale ?? context.trAdaptive.icon,
                  onChanged: (value) => setState(() => iconScale = value),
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
                _ScaleControl(
                  label: '行高',
                  value: lineHeightScale ?? context.trAdaptive.lineHeight,
                  onChanged: (value) => setState(() => lineHeightScale = value),
                ),
                _ScaleControl(
                  label: '字距',
                  value: letterSpacingScale ?? context.trAdaptive.letterSpacing,
                  onChanged: (value) =>
                      setState(() => letterSpacingScale = value),
                ),
                TrLink(
                  '恢复窗口自适应',
                  onTap: () => setState(() {
                    adaptiveEnabled = true;
                    componentScale = null;
                    iconScale = null;
                    spacingScale = null;
                    textScale = null;
                    lineHeightScale = null;
                    letterSpacingScale = null;
                  }),
                ),
              ],
            ),
          ),
          TrAdaptiveScope(
            enabled: adaptiveEnabled,
            componentScale: componentScale,
            iconScale: iconScale,
            spacingScale: spacingScale,
            textScale: textScale,
            lineHeightScale: lineHeightScale,
            letterSpacingScale: letterSpacingScale,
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
    },
  );
}

class _AdaptiveViewport extends StatelessWidget {
  const _AdaptiveViewport({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: SizedBox(
      width: width,
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(size: Size(width, MediaQuery.sizeOf(context).height)),
        child: child,
      ),
    ),
  );
}

class _ScaleBar extends StatelessWidget {
  const _ScaleBar({required this.label, required this.scale});

  final String label;
  final double scale;

  @override
  Widget build(BuildContext context) => TrProgress(
    labelWidget: TrText('$label · ${(scale * 100).round()}%'),
    value: ((scale - .7) / .6).clamp(0.0, 1.0),
  );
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
    padding: EdgeInsets.zero,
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
