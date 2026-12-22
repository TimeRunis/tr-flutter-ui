import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class ImageDemo extends StatelessWidget {
  const ImageDemo({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 14,
    children: [
      TrImage.asset(
        'assets/tray.png',
        width: 112,
        height: 112,
        fit: BoxFit.contain,
        semanticLabel: 'TR 托盘图标',
      ),
      TrText(
        '默认圆角 12px。加载时显示占位，失败时显示统一的错误图标。',
        style: context.ui.caption,
        textAlign: TextAlign.center,
      ),
    ],
  );
}
