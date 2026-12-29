import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

import 'catalog.dart';
import 'gallery.dart';
import 'pages.dart';

void main() => runApp(const DocsApp());

class DocsApp extends StatefulWidget {
  const DocsApp({super.key});
  @override
  State<DocsApp> createState() => _DocsAppState();
}

class _DocsAppState extends State<DocsApp> {
  late final _router = _DocsRouter(
    (dark) => setState(() => _mode = dark ? ThemeMode.dark : ThemeMode.light),
    (color) => setState(() => _backgroundColor = color),
    () => _mode == ThemeMode.dark
        ? const TrPalette(true).canvas
        : const TrPalette(false).canvas,
  );
  ThemeMode _mode = ThemeMode.light;
  Color? _backgroundColor;
  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'TR Flutter UI',
    debugShowCheckedModeBanner: false,
    theme: trTheme(background: _backgroundColor, primary: _backgroundColor),
    darkTheme: trTheme(
      dark: true,
      background: _backgroundColor,
      primary: _backgroundColor,
    ),
    themeMode: _mode,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('zh', 'CN')],
    routerDelegate: _router,
    routeInformationParser: const _Parser(),
  );
}

class _Parser extends RouteInformationParser<String> {
  const _Parser();
  @override
  Future<String> parseRouteInformation(RouteInformation information) {
    final path = information.uri.pathSegments.join('/');
    return SynchronousFuture(
      guides.containsKey(path) || catalog.containsKey(path) ? path : '',
    );
  }

  @override
  RouteInformation restoreRouteInformation(String configuration) =>
      RouteInformation(uri: Uri(path: '/$configuration'));
}

class _DocsRouter extends RouterDelegate<String>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<String> {
  _DocsRouter(this.setDark, this.setColor, this.defaultBackground);
  final ValueChanged<bool> setDark;
  final ValueChanged<Color?> setColor;
  final Color Function() defaultBackground;
  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  @override
  String currentConfiguration = '';
  void go(String id) {
    if (id == currentConfiguration) return;
    currentConfiguration = id;
    notifyListeners();
  }

  @override
  Future<void> setNewRoutePath(String configuration) async {
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
    currentConfiguration = configuration;
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    pages: [
      MaterialPage<void>(
        child: DocsShell(
          id: currentConfiguration,
          go: go,
          setDark: setDark,
          setColor: setColor,
          defaultBackground: defaultBackground,
        ),
      ),
    ],
    onDidRemovePage: (_) {},
  );
}

class DocsShell extends StatefulWidget {
  const DocsShell({
    super.key,
    required this.id,
    required this.go,
    required this.setDark,
    required this.setColor,
    required this.defaultBackground,
  });
  final String id;
  final ValueChanged<String> go;
  final ValueChanged<bool> setDark;
  final ValueChanged<Color?> setColor;
  final Color Function() defaultBackground;
  @override
  State<DocsShell> createState() => _DocsShellState();
}

class _DocsShellState extends State<DocsShell> {
  final scaffold = GlobalKey<ScaffoldState>();
  bool collapsed = false;
  String filter = '全部';
  void go(String id) {
    if (scaffold.currentState?.isDrawerOpen ?? false) {
      scaffold.currentState!.closeDrawer();
    }
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
    widget.go(id);
  }

  Future<void> search() async {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final result = await showDialog<String>(
      context: context,
      builder: (_) => const _Search(),
    );
    if (mounted && result != null) go(result);
  }

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final narrow = width < 600;
    final entry = catalog[widget.id];
    final title = guides[widget.id] ?? entry!.title;
    final side = _Side(id: widget.id, go: go, search: search);
    final content = switch (widget.id) {
      '' => Gallery(
        group: filter,
        onFilter: (g) => setState(() => filter = g),
        go: go,
      ),
      'examples' => Gallery(group: '案例', onFilter: (_) {}, go: go),
      'start' => const StartPage(),
      'api' => GlobalApiPage(go: go),
      'design' => const DesignPage(),
      'agent' => const AgentPage(),
      _ => DetailPage(entry: entry!, go: go),
    };
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): search,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): search,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          key: scaffold,
          drawer: wide
              ? null
              : Drawer(width: 268, child: SafeArea(child: side)),
          body: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide && !collapsed)
                  SizedBox(width: width > 1250 ? 250 : 224, child: side),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 62,
                        padding: EdgeInsets.symmetric(
                          horizontal: narrow ? 6 : 20,
                        ),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: ui.line)),
                        ),
                        child: Row(
                          children: [
                            TrToolButton(
                              wide ? LucideIcons.panelLeft : LucideIcons.menu,
                              wide ? (collapsed ? '展开侧栏' : '收起侧栏') : '打开导航',
                              () {
                                if (wide) {
                                  setState(() => collapsed = !collapsed);
                                } else {
                                  scaffold.currentState!.openDrawer();
                                }
                              },
                              size: 18,
                            ),
                            if (!narrow) ...[
                              const SizedBox(width: 4),
                              SizedBox(
                                height: 16,
                                child: VerticalDivider(color: ui.line),
                              ),
                              TextButton(
                                onPressed: () =>
                                    go(entry?.group == '案例' ? 'examples' : ''),
                                child: Text(
                                  entry == null
                                      ? '文档'
                                      : entry.group == '案例'
                                      ? '组合案例'
                                      : '组件',
                                  style: TextStyle(
                                    color: ui.muted,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Icon(
                                LucideIcons.chevronRight,
                                color: ui.muted,
                                size: 14,
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: Text(
                                title,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (!wide || collapsed)
                              TrToolButton(
                                LucideIcons.search,
                                '搜索文档',
                                search,
                                size: 18,
                              ),
                            if (narrow)
                              TrToolButton(
                                LucideIcons.bot,
                                'AI Agent 指南',
                                () => go('agent'),
                              )
                            else ...[
                              TextButton.icon(
                                onPressed: () => go('agent'),
                                icon: const Icon(LucideIcons.bot, size: 18),
                                label: const Text('AI Agent 指南'),
                              ),
                              SizedBox(
                                height: 16,
                                child: VerticalDivider(color: ui.line),
                              ),
                            ],
                            TrToolButton(
                              LucideIcons.palette,
                              '个性化颜色',
                              () => showDialog<void>(
                                context: context,
                                builder: (_) => _ThemeColorDialog(
                                  initialColor: context.ui.canvas,
                                  onChanged: widget.setColor,
                                  defaultColor: widget.defaultBackground(),
                                ),
                              ),
                              size: 18,
                            ),
                            TrToolButton(
                              ui.dark ? LucideIcons.sun : LucideIcons.moon,
                              ui.dark ? '切换浅色' : '切换深色',
                              () => widget.setDark(!ui.dark),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, size) {
                            final inset = size.maxWidth > 1050
                                ? 56.0
                                : size.maxWidth > 660
                                ? 36.0
                                : 18.0;
                            final pageContent = Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints:
                                    ['', 'examples'].contains(widget.id)
                                    ? const BoxConstraints()
                                    : const BoxConstraints(maxWidth: 860),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: content,
                                ),
                              ),
                            );
                            if (widget.id == '' || widget.id == 'examples') {
                              return Padding(
                                padding: EdgeInsets.fromLTRB(
                                  inset,
                                  narrow ? 26 : 40,
                                  inset,
                                  0,
                                ),
                                child: pageContent,
                              );
                            }
                            return SingleChildScrollView(
                              key: ValueKey(widget.id),
                              primary: false,
                              padding: EdgeInsets.fromLTRB(
                                inset,
                                narrow ? 26 : 40,
                                inset,
                                64,
                              ),
                              child: pageContent,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeColorDialog extends StatefulWidget {
  const _ThemeColorDialog({
    required this.initialColor,
    required this.defaultColor,
    required this.onChanged,
  });

  final Color initialColor;
  final Color defaultColor;
  final ValueChanged<Color?> onChanged;

  @override
  State<_ThemeColorDialog> createState() => _ThemeColorDialogState();
}

class _ThemeColorDialogState extends State<_ThemeColorDialog> {
  late HSVColor _color = HSVColor.fromColor(widget.initialColor);

  Color get _selectedColor => _color.toColor();

  String _hex(Color color) =>
      '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

  double _contrastRatio(Color first, Color second) {
    final firstLuminance = first.computeLuminance();
    final secondLuminance = second.computeLuminance();
    final lighter = math.max(firstLuminance, secondLuminance);
    final darker = math.min(firstLuminance, secondLuminance);
    return (lighter + .05) / (darker + .05);
  }

  void _update(HSVColor color) {
    setState(() => _color = color);
    widget.onChanged(color.toColor());
  }

  void _reset() {
    setState(() => _color = HSVColor.fromColor(widget.defaultColor));
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final sample = _selectedColor;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.sizeOf(context).height * .9,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text('个性化颜色', style: context.ui.title)),
                  TrToolButton(
                    LucideIcons.x,
                    '关闭',
                    () => Navigator.pop(context),
                    size: 17,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: TrColumn(
                    padding: EdgeInsets.zero,
                    spacing: 14,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const TrText(
                        '选择主题背景色，文字、图标、按钮和选中状态会即时适配。',
                        style: TextStyle(fontSize: 13),
                      ),
                      TrColorPicker(value: _color, onChanged: _update),
                      Row(
                        children: [
                          Expanded(
                            child: TrText(
                              '当前色值 ${_hex(sample)}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          TrBadge(8, backgroundColor: sample),
                        ],
                      ),
                      TrText(
                        'WCAG 对比度  深色 ${_contrastRatio(const Color(0xff202020), sample).toStringAsFixed(2)}:1'
                        '  ·  白色 ${_contrastRatio(Colors.white, sample).toStringAsFixed(2)}:1'
                        '  ·  文字 AA 4.5:1，图形 3:1',
                        style: const TextStyle(fontSize: 12),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: sample,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              IconTheme(
                                data: IconThemeData(color: readableOn(sample)),
                                child: const TrIcon(LucideIcons.sparkles),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: TrText(
                                  'TrText 会根据此背景自动选择文字对比色',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const TrText(
                        '颜色设置仅保存在当前页面会话中，刷新后恢复默认。',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: _reset,
                    icon: const TrIcon(LucideIcons.rotateCcw, size: 16),
                    label: const Text('恢复默认'),
                  ),
                  const Spacer(),
                  TrButton('完成', onPressed: () => Navigator.pop(context)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const guideIcons = {
  '': LucideIcons.layoutGrid,
  'start': LucideIcons.bookOpen,
  'api': LucideIcons.slidersHorizontal,
  'design': LucideIcons.palette,
  'examples': LucideIcons.blocks,
  'agent': LucideIcons.bot,
};

class _Side extends StatelessWidget {
  const _Side({required this.id, required this.go, required this.search});
  final String id;
  final ValueChanged<String> go;
  final VoidCallback search;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    Widget link(String key, String title, IconData icon) {
      final active =
          id == key || (key == 'examples' && catalog[id]?.group == '案例');
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Semantics(
          selected: active,
          button: true,
          child: Material(
            color: active ? context.selectionTint : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => go(key),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 14,
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 17, color: active ? ui.ink : ui.muted),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: active
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: ui.panel,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 23, 14, 22),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: ui.ink,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(LucideIcons.layers, size: 21, color: ui.canvas),
                ),
                const SizedBox(width: 11),
                const Flexible(
                  child: Text(
                    'TR Flutter UI',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TrCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: search,
              child: Row(
                children: [
                  Icon(LucideIcons.search, size: 16, color: ui.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '搜索文档',
                      style: TextStyle(fontSize: 13, color: ui.muted),
                    ),
                  ),
                  Text(
                    defaultTargetPlatform == TargetPlatform.macOS
                        ? '⌘ K'
                        : 'Ctrl K',
                    style: ui.caption,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView(
              primary: false,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
              children: [
                for (final g in guides.entries)
                  if (g.key != 'agent')
                    link(g.key, g.value, guideIcons[g.key]!),
                for (final g in groups)
                  if (g != '案例') ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 24, 0, 8),
                      child: Text(
                        '$g组件',
                        style: ui.caption.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                    for (final item in entries)
                      if (item.group == g) link(item.id, item.title, item.icon),
                  ],
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                Icon(LucideIcons.box, size: 16, color: ui.muted),
                const SizedBox(width: 10),
                Text('v0.1.7', style: ui.caption),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Flutter 3.50.2',
                    style: ui.caption,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Search extends StatefulWidget {
  const _Search();
  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final results = <String, String>{
      for (final g in guides.entries)
        if (g.value.toLowerCase().contains(query.trim().toLowerCase()))
          g.key: g.value,
      for (final item in entries)
        if (item.matches(query)) item.id: item.title,
      if (GlobalApiPage.matches(query)) 'api': guides['api']!,
    };
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 490),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: TextField(
                autofocus: true,
                onChanged: (s) => setState(() => query = s),
                onSubmitted: (_) {
                  if (results.isNotEmpty) {
                    Navigator.pop(context, results.keys.first);
                  }
                },
                decoration: InputDecoration(
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  hintText: '组件、API 或参数名',
                  suffixIcon: TrToolButton(
                    LucideIcons.x,
                    '关闭搜索',
                    () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
            Flexible(
              child: results.isEmpty
                  ? const TrEmptyView('未找到文档', icon: LucideIcons.search)
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      children: [
                        for (final match in results.entries)
                          TrMenuRow(
                            match.value,
                            leading: Icon(
                              guideIcons[match.key] ?? catalog[match.key]!.icon,
                              size: 17,
                            ),
                            subtitle: catalog[match.key] == null
                                ? null
                                : Text(
                                    catalog[match.key]!.api,
                                    style: context.ui.caption,
                                  ),
                            onTap: () => Navigator.pop(context, match.key),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
