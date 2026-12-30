import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class FiltersDemo extends StatefulWidget {
  const FiltersDemo({super.key});
  @override
  State<FiltersDemo> createState() => _FiltersDemoState();
}

class _FiltersDemoState extends State<FiltersDemo> {
  int index = 0;
  bool glass = true;
  bool advanced = false;
  TrLiquidGlassStyle style = const TrLiquidGlassStyle();

  @override
  Widget build(BuildContext context) => TrColumn(
    padding: EdgeInsets.zero,
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: context.trAdaptive.componentSize(190),
        child: TrFloatingFilters(
          const [
            TrFilterTab('全部', LucideIcons.inbox),
            TrFilterTab('待办', LucideIcons.clock, badge: 3),
            TrFilterTab('完成', LucideIcons.check),
          ],
          index,
          (i) => setState(() => index = i),
          glass: glass,
          glassStyle: style,
          pageBuilder: (context, i) => DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                context.trAdaptive.componentSize(18),
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.ui.panel,
                  context.ui.soft,
                  context.highlight.withValues(alpha: .36),
                  context.ui.success.withValues(alpha: .24),
                ],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: context.trAdaptive.componentSize(84),
              ),
              child: Center(
                child: TrText(
                  ['全部 12 个项目', '3 个待办项目', '5 个已完成项目'][i],
                  variant: TrTextVariant.title,
                  color: context.ui.ink,
                ),
              ),
            ),
          ),
        ),
      ),
      const TrText(
        '左右拖动底栏查看折射效果。折射率设为 1 可单独关闭折射。',
        variant: TrTextVariant.label,
      ),
      TrSwitch(
        '液态玻璃',
        value: glass,
        onChanged: (value) => setState(() => glass = value),
      ),
      if (glass) ...[
        control(
          '折射率',
          style.refractiveIndex,
          2.5,
          (v) => style.copyWith(refractiveIndex: v),
          min: 1,
          step: .01,
        ),
        TrAccordion(
          title: '更多玻璃参数',
          expanded: advanced,
          onChanged: (value) => setState(() => advanced = value),
          child: TrColumn(
            padding: EdgeInsets.zero,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              control(
                '中心放大',
                style.centerZoom,
                .35,
                (v) => style.copyWith(centerZoom: v),
                step: .005,
              ),
              control(
                '折射边缘宽度',
                style.edgeWidth,
                48,
                (v) => style.copyWith(edgeWidth: v),
              ),
              control(
                '边缘偏移',
                style.edgeDisplacement,
                24,
                (v) => style.copyWith(edgeDisplacement: v),
              ),
              control(
                '色散',
                style.dispersion,
                8,
                (v) => style.copyWith(dispersion: v),
              ),
              control(
                '背景模糊',
                style.blurSigma,
                40,
                (v) => style.copyWith(blurSigma: v),
              ),
              control(
                '底色不透明度',
                style.tintOpacity,
                1,
                (v) => style.copyWith(tintOpacity: v),
                step: .01,
              ),
              control(
                '镜片形变倍率',
                style.lensExpansion,
                2,
                (v) => style.copyWith(lensExpansion: v),
                step: .01,
              ),
            ],
          ),
        ),
        TrButton(
          '恢复默认参数',
          style: TrButtonStyle.secondary,
          compact: true,
          onPressed: () => setState(() => style = const TrLiquidGlassStyle()),
        ),
      ],
    ],
  );

  Widget control(
    String label,
    double value,
    double max,
    TrLiquidGlassStyle Function(double) update, {
    double min = 0,
    double step = .2,
  }) => TrColumn(
    padding: EdgeInsets.zero,
    mainAxisSize: MainAxisSize.min,
    spacing: 0,
    children: [
      TrRow(
        title: TrText(label),
        trailing: TrText(
          value.toStringAsFixed(
            step < .01
                ? 3
                : step < .1
                ? 2
                : 1,
          ),
        ),
        minHeight: 0,
        padding: EdgeInsets.zero,
      ),
      TrSlider(
        min: min,
        max: max,
        value: value,
        divisions: ((max - min) / step).round(),
        onChanged: (v) => setState(() => style = update(v)),
      ),
    ],
  );
}
