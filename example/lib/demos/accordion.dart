import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class AccordionDemo extends StatefulWidget {
  const AccordionDemo({super.key});
  @override
  State<AccordionDemo> createState() => _AccordionDemoState();
}

class _AccordionDemoState extends State<AccordionDemo> {
  int? index = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: [
      for (final (i, title) in ['支持哪些平台？', '如何切换主题？'].indexed)
        TrAccordion(
          title: title,
          titleWidget: i == 0
              ? const Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    TrIcon(LucideIcons.circleHelp),
                    TrText('支持哪些平台？', autoContrast: false),
                    TrTag('常见问题', tone: TrTone.info),
                  ],
                )
              : null,
          expanded: index == i,
          onChanged: (v) => setState(() => index = v ? i : null),
          child: Text(
            ['可用于 Flutter 移动端、桌面端与 Web。', '通过 MaterialApp 的 themeMode 切换。'][i],
          ),
        ),
    ],
  );
}
