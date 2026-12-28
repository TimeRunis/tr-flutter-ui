import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

void main() => runApp(const GlobalApiExample());

class GlobalApiExample extends StatelessWidget {
  const GlobalApiExample({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: trTheme(primary: const Color(0xff23735e)),
    darkTheme: trTheme(dark: true, primary: const Color(0xff69d3a1)),
    themeMode: ThemeMode.system,
    builder: (context, child) => TrAdaptiveScope(
      spacingScale: 1.1,
      lineHeightScale: 1.05,
      child: TrMotionScope(
        duration: const Duration(milliseconds: 300),
        child: child!,
      ),
    ),
    home: const _Settings(),
  );
}

class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: SingleChildScrollView(
        child: TrColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TrText('设置', variant: TrTextVariant.h2),
            const TrCard(
              // 卡片已提供内边距，内层列只负责行与行之间的间隔。
              child: TrColumn(
                padding: EdgeInsets.zero,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TrRow(
                    leading: TrIcon(LucideIcons.bell, size: TrIconSize.h3),
                    title: TrText('消息通知', bold: true, autoContrast: false),
                    trailing: TrText('已开启', autoContrast: false),
                  ),
                  TrRow(
                    leading: TrIcon(LucideIcons.moon, size: TrIconSize.h3),
                    title: TrText('外观', autoContrast: false),
                    trailing: TrText('跟随系统', autoContrast: false),
                  ),
                ],
              ),
            ),
            // 原生控件按需换算一次。上面的框架组件直接使用基准值。
            Padding(
              padding: EdgeInsets.all(context.trAdaptive.space(8)),
              child: Text(
                '保存后立即生效',
                style: trAdaptiveTextStyle(context, context.ui.caption),
              ),
            ),
            TrButton('保存', onPressed: () => showTrToast(context, '已保存')),
          ],
        ),
      ),
    ),
  );
}
