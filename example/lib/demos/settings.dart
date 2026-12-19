import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class SettingsDemo extends StatefulWidget {
  const SettingsDemo({super.key});
  @override
  State<SettingsDemo> createState() => _SettingsDemoState();
}

class _SettingsDemoState extends State<SettingsDemo> {
  int mode = 0;
  bool sound = true, preview = false, saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('接收通知', style: context.ui.title),
      const SizedBox(height: 16),
      TrSelect<int>(
        options: const {0: '应用内提醒', 1: '系统提醒', 2: '静默'},
        value: mode,
        onChanged: (v) => setState(() {
          mode = v;
          saved = false;
        }),
      ),
      const SizedBox(height: 12),
      TrSwitch(
        '播放提示音',
        value: sound,
        onChanged: mode == 2
            ? null
            : (v) => setState(() {
                sound = v;
                saved = false;
              }),
      ),
      TrSwitch(
        '显示正文',
        value: preview,
        onChanged: mode == 2
            ? null
            : (v) => setState(() {
                preview = v;
                saved = false;
              }),
      ),
      const SizedBox(height: 12),
      if (saved)
        const TrNotice('已保存本次预览', tone: TrTone.success)
      else
        TrButton('保存', onPressed: () => setState(() => saved = true)),
    ],
  );
}
