import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class LongTextDemo extends StatefulWidget {
  const LongTextDemo({super.key});

  @override
  State<LongTextDemo> createState() => _LongTextDemoState();
}

class _LongTextDemoState extends State<LongTextDemo> {
  late final TextEditingController controller;
  bool indent = true;
  double indentEm = 2;
  String indentText = '';
  double fontSize = 16;
  double lineHeight = 1.55;
  double paragraphSpacing = 12;

  static const _content =
      '长文本适合说明、介绍和阅读型内容。组件会按换行拆分段落，并为每一段单独应用首行缩进。\n'
      '字体大小、行高和段落间距可以分别调整，实际折行会根据可用宽度与文字缩放重新计算。\n'
      '需要分页阅读时，可以使用独立的 TrLongTextPager 组件。';

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: _content);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TrColumn(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      TrSwitch(
        '段首缩进',
        value: indent,
        onChanged: (value) => setState(() => indent = value),
      ),
      TrRow(
        title: const TrText('缩进宽度'),
        trailing: TrText('${indentEm.toStringAsFixed(1)} em'),
        padding: EdgeInsets.zero,
        minHeight: 0,
      ),
      TrSlider(
        value: indentEm,
        min: 0,
        max: 4,
        divisions: 8,
        label: '${indentEm.toStringAsFixed(1)} em',
        onChanged: (value) => setState(() => indentEm = value),
      ),
      TrInput(
        label: '缩进字符（可选）',
        initialValue: indentText,
        hint: '例如：·· 或 ›，留空时只保留缩进宽度',
        onChanged: (value) => setState(() => indentText = value),
      ),
      TrRow(
        title: const TrText('字体大小'),
        trailing: TrText('${fontSize.round()} px'),
        padding: EdgeInsets.zero,
        minHeight: 0,
      ),
      TrSlider(
        value: fontSize,
        min: 12,
        max: 24,
        divisions: 12,
        label: '${fontSize.round()} px',
        onChanged: (value) => setState(() => fontSize = value),
      ),
      TrRow(
        title: const TrText('行高'),
        trailing: TrText('${lineHeight.toStringAsFixed(2)} ×'),
        padding: EdgeInsets.zero,
        minHeight: 0,
      ),
      TrSlider(
        value: lineHeight,
        min: 1,
        max: 2.2,
        divisions: 12,
        label: '${lineHeight.toStringAsFixed(2)} ×',
        onChanged: (value) => setState(() => lineHeight = value),
      ),
      TrRow(
        title: const TrText('段落间距'),
        trailing: TrText('${paragraphSpacing.round()} px'),
        padding: EdgeInsets.zero,
        minHeight: 0,
      ),
      TrSlider(
        value: paragraphSpacing,
        min: 0,
        max: 24,
        divisions: 12,
        label: '${paragraphSpacing.round()} px',
        onChanged: (value) => setState(() => paragraphSpacing = value),
      ),
      TrLongTextField(
        controller: controller,
        label: '输入要预览的长文本',
        hint: '每个非空行会显示为一个段落',
        onChanged: (_) => setState(() {}),
      ),
      TrLongText(
        controller.text,
        fontSize: fontSize,
        lineHeight: lineHeight,
        paragraphSpacing: paragraphSpacing,
        indentParagraphs: indent,
        indentEm: indentEm,
        indentText: indentText,
      ),
    ],
  );
}
