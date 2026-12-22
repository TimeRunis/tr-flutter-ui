import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class ProgressDemo extends StatefulWidget {
  const ProgressDemo({super.key});
  @override
  State<ProgressDemo> createState() => _ProgressDemoState();
}

class _ProgressDemoState extends State<ProgressDemo> {
  double progress = .68;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TrProgress(
        label: '导入数据',
        value: progress,
        labelWidget: const Row(
          spacing: 8,
          children: [
            TrIcon(LucideIcons.folderInput, size: 16),
            TrText('导入数据', autoContrast: false),
            TrTag('进行中', tone: TrTone.info),
          ],
        ),
      ),
      const SizedBox(height: 18),
      TrSlider(value: progress, onChanged: (v) => setState(() => progress = v)),
      const SizedBox(height: 16),
      const TrProgress(label: '同步记录'),
      const SizedBox(height: 18),
      const TrBusy(),
    ],
  );
}
