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

  @override
  Widget build(BuildContext context) {
    final fill = _fills[_index];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TrText(
            '${_names[_index]}背景上的自动对比文字',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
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
        const SizedBox(height: 12),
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
              style: TextStyle(fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }
}
