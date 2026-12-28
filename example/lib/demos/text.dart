import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class TextDemo extends StatefulWidget {
  const TextDemo({super.key});
  @override
  State<TextDemo> createState() => _TextDemoState();
}

class _TextDemoState extends State<TextDemo> {
  static const _fills = [
    Color(0xff1478e8),
    Color(0xffffde72),
    Color(0xff23735e),
    Color(0xfff1f1f1),
  ];
  static const _names = ['品牌蓝', '浅黄色', '深绿色', '浅灰色'];
  int _index = 0;
  bool _bold = true;

  @override
  Widget build(BuildContext context) {
    final fill = _fills[_index];
    return TrColumn(
      padding: EdgeInsets.zero,
      mainAxisSize: MainAxisSize.min,
      children: [
        const TrColumn(
          padding: EdgeInsets.zero,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            TrText('H1  页面标题', variant: TrTextVariant.h1),
            TrText('H2  章节标题', variant: TrTextVariant.h2),
            TrText('H3  区块标题', variant: TrTextVariant.h3),
            TrText('H4  卡片标题', variant: TrTextVariant.h4),
            TrText('H5  分组标题', variant: TrTextVariant.h5),
            TrText('H6  段落标题', variant: TrTextVariant.h6),
          ],
        ),
        TrSwitch(
          '加粗正文',
          value: _bold,
          onChanged: (value) => setState(() => _bold = value),
        ),
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 16) *
              context.trAdaptive.spacing,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TrText(
            '${_names[_index]}背景上的自动对比文字',
            textAlign: TextAlign.center,
            variant: TrTextVariant.body,
            bold: _bold,
          ),
        ),
        Wrap(
          spacing: context.trAdaptive.space(10),
          runSpacing: context.trAdaptive.space(8),
          alignment: WrapAlignment.center,
          children: [
            for (final (index, color) in _fills.indexed)
              Tooltip(
                message: _names[index],
                child: Semantics(
                  button: true,
                  selected: index == _index,
                  label: _names[index],
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setState(() => _index = index),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: index == _index
                              ? context.ui.ink
                              : context.ui.line,
                          width: index == _index ? 2 : 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff1478e8), Color(0xff23735e)],
            ),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TrText(
              '渐变背景需显式传入 background',
              background: Color(0xff1478e8),
              variant: TrTextVariant.caption,
            ),
          ),
        ),
      ],
    );
  }
}
