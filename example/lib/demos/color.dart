import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class ColorDemo extends StatefulWidget {
  const ColorDemo({super.key});
  @override
  State<ColorDemo> createState() => _ColorDemoState();
}

class _ColorDemoState extends State<ColorDemo> {
  HSVColor color = const HSVColor.fromAHSV(1, 161, .65, .58);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TrColorPicker(value: color, onChanged: (v) => setState(() => color = v)),
      const SizedBox(height: 18),
      Text(
        '#${color.toColor().toARGB32().toRadixString(16).substring(2).toUpperCase()}',
        style: TextStyle(
          color: readableAccent(color.toColor(), context.ui.canvas),
        ),
      ),
    ],
  );
}
