import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class SwitchDemo extends StatefulWidget {
  const SwitchDemo({super.key});
  @override
  State<SwitchDemo> createState() => _SwitchDemoState();
}

class _SwitchDemoState extends State<SwitchDemo> {
  bool enabled = true, preview = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TrSwitch(
        '接收通知',
        labelWidget: const Row(
          spacing: 8,
          children: [
            TrText('接收通知', autoContrast: false),
            TrTag('推荐', tone: TrTone.info),
          ],
        ),
        value: enabled,
        onChanged: (v) => setState(() => enabled = v),
      ),
      TrSwitch(
        '显示预览',
        subtitle: '在通知中显示正文',
        subtitleWidget: const TrText('通知中显示正文，并保留两行说明'),
        value: preview,
        onChanged: enabled ? (v) => setState(() => preview = v) : null,
      ),
    ],
  );
}
