import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

import 'catalog.dart';
import 'gallery.dart';

part 'global_api.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.entry, required this.go});
  final Entry entry;
  final ValueChanged<String> go;
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool code = false;
  int generation = 0;
  late final source = rootBundle.loadString(widget.entry.source);
  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final ui = context.ui;
    final cases = entry.group == '案例';
    final related = entries
        .where((item) => item.group == entry.group && item != entry)
        .take(3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeading(entry.title, entry.description, subtitle: entry.api),
        const SizedBox(height: 26),
        TrCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 152),
                          child: TrTabs(
                            const ['预览', '源码'],
                            code ? 1 : 0,
                            (n) => setState(() => code = n == 1),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (!code)
                      TrToolButton(
                        LucideIcons.rotateCcw,
                        '重置示例',
                        () => setState(() => generation++),
                        size: 16,
                      ),
                    _Copy(load: () => source),
                  ],
                ),
              ),
              const Divider(),
              Offstage(
                offstage: code,
                child: TickerMode(
                  enabled: !code,
                  child: ColoredBox(
                    color: Color.lerp(ui.canvas, ui.panel, .42)!,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 250),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: MediaQuery.sizeOf(context).width < 450
                              ? 10
                              : 26,
                          vertical: 36,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: Material(
                              key: ValueKey(generation),
                              type: MaterialType.transparency,
                              child: entry.demo,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (code)
                FutureBuilder<String>(
                  future: source,
                  builder: (_, s) => s.hasData
                      ? _Code(s.data!)
                      : s.hasError
                      ? const TrErrorLine('示例文件加载失败')
                      : const TrBusy(),
                ),
            ],
          ),
        ),
        _Heading(cases ? '组合说明' : '参数与用法'),
        _Table(entry.properties),
        if (related.isNotEmpty) ...[
          _Heading('同类${cases ? '案例' : '组件'}'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in related)
                TrButton(
                  item.title,
                  icon: item.icon,
                  style: TrButtonStyle.secondary,
                  onPressed: () => widget.go(item.id),
                ),
            ],
          ),
        ],
        const SizedBox(height: 28),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(LucideIcons.arrowLeft, size: 16),
            onPressed: () => widget.go(cases ? 'examples' : ''),
            label: Text(cases ? '所有案例' : '组件总览'),
          ),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 16),
    child: Semantics(
      header: true,
      child: TrText(title, variant: TrTextVariant.title, autoContrast: false),
    ),
  );
}

class _Copy extends StatelessWidget {
  const _Copy({required this.load});
  final Future<String> Function() load;
  @override
  Widget build(BuildContext context) =>
      TrToolButton(LucideIcons.copy, '复制源码', () async {
        try {
          await Clipboard.setData(ClipboardData(text: await load()));
          if (context.mounted) showTrToast(context, '已复制到剪贴板');
        } catch (_) {
          if (context.mounted) showTrToast(context, '无法访问剪贴板，请选中文本复制');
        }
      }, size: 16);
}

class _Table extends StatelessWidget {
  const _Table(this.values);
  final Map<String, String> values;
  @override
  Widget build(BuildContext context) => SelectionArea(
    child: LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxWidth < 600;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(),
            for (final entry in values.entries) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Wrap(
                  spacing: 24,
                  runSpacing: 6,
                  children: [
                    SizedBox(
                      width: compact ? box.maxWidth : box.maxWidth * .4,
                      child: Text(
                        entry.key,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          height: 1.55,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: compact ? box.maxWidth : box.maxWidth * .6 - 24,
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          color: context.ui.muted,
                          fontSize: 14,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
            ],
          ],
        );
      },
    ),
  );
}

class _Code extends StatelessWidget {
  const _Code(this.source);
  final String source;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final spans = <TextSpan>[];
    source.trimRight().splitMapJoin(
      RegExp(
        r"'[^'\n]*'|\b(import|class|const|final|void|extends|return|if|else|async|await|true|false|null|super|override|required|this)\b|\b[A-Z]\w*",
      ),
      onMatch: (match) {
        final text = match[0]!;
        final color = text.startsWith("'")
            ? ui.success
            : match[1] != null
            ? context.highlight
            : ui.dark
            ? const Color(0xffd6afff)
            : const Color(0xff8045a7);
        spans.add(
          TextSpan(
            text: text,
            style: TextStyle(color: color),
          ),
        );
        return '';
      },
      onNonMatch: (text) {
        spans.add(TextSpan(text: text));
        return '';
      },
    );
    return ColoredBox(
      color: ui.panel,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: SelectableText.rich(
          TextSpan(children: spans),
          style: TextStyle(
            color: ui.ink,
            fontSize: 13,
            height: 1.7,
            fontFamily: 'monospace',
            fontFamilyFallback: const ['Noto Sans CJK SC'],
          ),
        ),
      ),
    );
  }
}

class _Snippet extends StatelessWidget {
  const _Snippet(this.name, this.source);
  final String name, source;
  @override
  Widget build(BuildContext context) => TrCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 18, right: 6),
          child: Row(
            children: [
              Expanded(child: Text(name, style: context.ui.caption)),
              _Copy(load: () async => source),
            ],
          ),
        ),
        const Divider(),
        _Code(source),
      ],
    ),
  );
}

class StartPage extends StatelessWidget {
  const StartPage({super.key});
  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PageHeading(
        '快速开始',
        '使用 Flutter 3.50.2 和 Dart 3.14.2 或兼容的新版本。组件库可作为本地 Flutter 包接入。',
      ),
      _Heading('1. 添加依赖'),
      Text('示例假设应用目录与 tr-flutter-ui 同级。请在应用的 pubspec.yaml 中添加依赖，按实际目录调整相对路径。'),
      SizedBox(height: 14),
      _Snippet('pubspec.yaml', """dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.13.0
  tr_flutter_ui:
    path: ../tr-flutter-ui

flutter:
  uses-material-design: true"""),
      SizedBox(height: 14),
      Text('在应用目录运行 flutter pub get。新文件从公共入口导入控件，迁移同名组件时为组件库添加前缀。'),
      _Heading('2. 配置主题'),
      _Snippet(
        'lib/main.dart',
        """import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

void main() => runApp(MaterialApp(
  theme: trTheme(),
  darkTheme: trTheme(dark: true),
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  supportedLocales: const [Locale('zh', 'CN')],
  home: Scaffold(
    body: Center(
      child: Builder(
        builder: (context) => TrButton(
          '保存',
          icon: LucideIcons.check,
          onPressed: () => showTrToast(context, '已保存'),
        ),
      ),
    ),
  ),
));""",
      ),
      _Heading('3. 复用示例'),
      Text(
        '打开任意组件，点击“源码”可复制完整的 Widget 文件。将示例放在 Scaffold 下并保持有界宽度。内容较长时使用滚动容器。',
      ),
    ],
  );
}

class DesignPage extends StatelessWidget {
  const DesignPage({super.key});
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final colors = {
      'canvas': ui.canvas,
      'panel': ui.panel,
      'soft': ui.soft,
      'selected': ui.selected,
      'ink': ui.ink,
      'muted': ui.muted,
      'line': ui.line,
      'success': ui.success,
      'danger': ui.danger,
      'highlight': context.highlight,
      'accent': context.accent,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeading('设计规范', '界面采用低对比侧栏、留白与圆角。切换右上角主题，查看当前色值。'),
        const _Heading('语义色'),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final entry in colors.entries)
              SizedBox(
                width: 165,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: entry.value,
                        border: Border.all(color: ui.line),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.key),
                        SelectableText(
                          '#${entry.value.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                          style: ui.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
        const _Heading('字号与层级'),
        const TrCard(
          child: TrColumn(
            padding: EdgeInsets.zero,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText('H1  页面标题  32', variant: TrTextVariant.h1),
              TrText('H2  章节标题  26', variant: TrTextVariant.h2),
              TrText('H3  区块标题  22', variant: TrTextVariant.h3),
              TrText('H4  卡片标题  20', variant: TrTextVariant.h4),
              TrText('H5  分组标题  17', variant: TrTextVariant.h5),
              TrText('H6  段落标题  15', variant: TrTextVariant.h6),
              TrText('正文  15，行高 1.5', variant: TrTextVariant.body),
              TrText('列表与操作  14', variant: TrTextVariant.label),
              TrText('辅助信息  12，行高 1.4', variant: TrTextVariant.caption),
            ],
          ),
        ),
        const _Heading('容器使用原则'),
        const _Table(containerPrinciples),
        const _Heading('布局与交互'),
        const _Table({
          '间距': '以 4 为基本单位，常用 8、12、16、24、32。',
          '形状': '菜单行 12，表单输入框 13，卡片 16，弹窗 24。',
          '可访问性': '保留系统文字缩放。主要操作区至少 44，图标按钮提供具体动作提示。',
          '动效': '页面默认 400 ms，短反馈为页面时长的 36%。遵循系统减少动画设置。',
        }),
        const _Heading('自定义主题'),
        const Text('使用 trTheme 设置主色和背景色。主按钮保留指定的填充色，文本和图标按背景亮度调整对比度。'),
        const SizedBox(height: 12),
        const _Snippet('Dart', """final app = MaterialApp(
  theme: trTheme(primary: const Color(0xff23735e)),
  darkTheme: trTheme(dark: true, primary: const Color(0xff69d3a1)),
  home: const Scaffold(body: TrEmptyView('暂无数据')),
);"""),
      ],
    );
  }
}

class AgentPage extends StatefulWidget {
  const AgentPage({super.key});
  @override
  State<AgentPage> createState() => _AgentPageState();
}

class _AgentPageState extends State<AgentPage> {
  final source = rootBundle.loadString('assets/agent.md');
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageHeading(
        'AI Agent 指南',
        '把下面的 Markdown 交给编码助手，用于选择组件、接入主题和验证修改。',
      ),
      const SizedBox(height: 18),
      FutureBuilder<String>(
        future: source,
        builder: (context, s) {
          if (s.hasError) return const TrErrorLine('指南加载失败');
          if (!s.hasData) return const TrBusy();
          return SelectionArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: TrButton(
                    '复制完整指南',
                    icon: LucideIcons.copy,
                    onPressed: () async {
                      try {
                        await Clipboard.setData(ClipboardData(text: s.data!));
                        if (context.mounted) {
                          showTrToast(context, '已复制 Markdown');
                        }
                      } catch (_) {
                        if (context.mounted) {
                          showTrToast(context, '请手动选择下方指南复制');
                        }
                      }
                    },
                  ),
                ),
                for (final line
                    in s.data!
                        .split('\n')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty && !s.startsWith('# ')))
                  if (line.startsWith('## '))
                    _Heading(line.substring(3))
                  else
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        line
                            .replaceAll('`', '')
                            .replaceFirst(RegExp(r'^- '), '•  '),
                        style: const TextStyle(fontSize: 15, height: 1.75),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    ],
  );
}
