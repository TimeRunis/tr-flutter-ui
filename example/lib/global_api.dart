part of 'pages.dart';

/// Keep the API search index and the reference tables in sync.
const _apiSections = <String, Map<String, String>>{
  '自适应尺寸': {
    'TrAdaptiveScope(child: …)': '默认按窗口逻辑宽度缩放。放在 MaterialApp.builder 中可覆盖导航器、页面与浮层。嵌套时取最近的作用域，未填写的比例在该层重新计算。',
    'enabled · bool': '默认 true。设为 false 会忽略本层的所有倍率，统一使用 1。系统无障碍文字缩放仍然生效。',
    'componentScale · double?':
        '控件尺寸、最小尺寸与圆角。宽度从 360 到 420 时由 0.82 增至 1，从 1280 到 1920 时由 1 增至 1.12。',
    'iconScale · double?': '图标大小。省略时跟随组件比例。传 1 可单独固定为基准大小。',
    'spacingScale · double?': '内外边距、元素和段落间距。窄屏下限 0.8，宽屏上限 1.1。',
    'textScale · double?': '框架字号。窄屏下限 0.94，宽屏上限 1.05，之后由 Flutter 应用系统文字缩放。',
    'lineHeightScale · double?':
        '行高倍数的倍率，默认 1。若合并样式后没有行高，设为非 1 时以 1.2 为基准。例如行高 1.5 乘 1.1 得到 1.65。',
    'letterSpacingScale · double?': '已有字距和词距的倍率，省略时跟随文字比例。不会为未设置的字距添加固定值。',
    '倍率取值':
        '只传正数。传入的倍率直接替代该项自动比例。自动值在 420–1280 保持 1，在两侧区间线性过渡，超出 360–1920 后保持边界值。',
  },
  '容器使用原则': containerPrinciples,
  '自定义控件': {
    'context.trAdaptive / TrAdaptiveScope.of(context)':
        '返回当前 TrAdaptiveScale。在作用域下方的 build 中读取，随窗口和配置更新。框架组件直接传基准值，避免重复缩放。',
    'TrAdaptiveScale.forWidth(width)': '仅按传入的逻辑宽度计算默认值，适用于模拟预览。不会读取作用域配置。',
    'componentSize(value) / iconSize(value) / space(value)': '分别换算控件、图标和间距。例如原生 Padding 可用 EdgeInsets.all(context.trAdaptive.space(16))。',
    'fontSize(value) / lineHeightValue(value)':
        '分别换算字号与行高倍数。行高倍数不能直接当作一行文字的实际像素高度。',
    'touchTarget(value) / visualDensity':
        '前者返回至少 44 逻辑像素的交互尺寸，后者为原生 Material 控件提供 VisualDensity。',
    'trAdaptiveTextStyle(context, [style])':
        '合并 DefaultTextStyle 和传入的 TextStyle，换算字号、行高、字距和词距。适用于原生 Text。',
    'trAdaptiveTextTheme(context, textTheme)':
        '批量换算原生 TextTheme。避免让 TrText 再次缩放已经适配过的文字样式。',
    'TrAppBar.adaptive(context, title)':
        '同步缩放工具栏高度和 preferredSize。普通 TrAppBar 的高度固定为 56 逻辑像素。',
  },
  '主题与颜色': {
    'trTheme({dark, primary, background})': '返回 ThemeData。dark 默认 false。primary 指定主按钮填充色，框架会按背景调整强调色。指定 background 时，框架按背景对比度选择明暗模式。',
    'context.ui / TrPalette': '读取当前主题的调色板。canvas、panel、soft、selected 用于背景，ink、muted、line 用于文字和边框，success、danger 用于状态。切换主题时在 build 中重新读取。',
    'context.accent / context.highlight / context.selectionTint':
        '依次用于强调色、链接高亮和选中底色。默认灰阶主题下，highlight 提供蓝色高亮。',
    'readableOn(background)': '返回白色与 #202020 中对比度较高的前景色。传入最终显示的纯色背景。',
    'readableAccent(color, surface)':
        '尽量保留原色，逐步向高对比前景色调整，目标对比度为 4.5:1。无法达到时返回 readableOn(surface)。',
  },
  '文字与图标': {
    'TrTextVariant.h1 – h6': '按从大到小的顺序使用 32、26、22、20、17、15，默认字重 600。标题级别只控制排版，读屏标题可另用 Semantics(header: true)。',
    'TrText.variant / context.ui': '可选 body、label、caption、title、heading，分别为 15、14、12、17、26。省略 variant 时继承外层文字样式。context.ui 上的同名样式还包含语义色。',
    'TrText.bold':
        'true 加粗到 700，false 使用常规字重 400。省略时按 style、variant、外层样式的顺序取字重。',
    'TrIconSize.h1 – h6': '依次为 32、28、24、20、18、16。传给 TrIcon 的 size，默认 h5。可直接传数值，或用 adaptiveSize: false 固定逻辑尺寸。',
  },
  '动效': {
    'TrMotionScope(duration: …, child: …)':
        '为子树设置框架动效时长。未配置时为 400 毫秒。系统要求减少动画时，context.motion 优先返回零。',
    'context.motion / context.feedbackTime':
        '读取页面动效和短反馈时长。短反馈取页面时长的 36%，默认 144 毫秒。',
    'context.dialogMotion':
        '返回弹窗可用的 AnimationStyle，进入使用 easeOutCubic，退出使用 easeInCubic。',
    'TrMotionBuilder / TrAppPageTransitions': '前者将传入动画转换为带曲线的进度。后者接收时长，可在 PageTransitionsTheme.builders 中为指定平台配置路由过渡。',
  },
  '弹窗与反馈': {
    'showTrToast(context, message)': '在最近的 Overlay 中按内容显示提示，默认底部居中停留 3 秒。通过 alignment、duration、padding 和 margin 调整位置、时长和留白。支持 action 与 messageWidget。',
    'hideTrToast(context, alignment: …)':
        '关闭指定位置的轻提示，省略 alignment 关闭当前 Overlay 内所有轻提示。',
    'showTrConfirm(context, title, detail, action)':
        '返回 Future<bool>。仅确认时返回 true，取消或关闭返回 false。',
    'showTrPanel<T>(context: …, builder: …)':
        '显示自定义面板。可传入 TrPanelAnchor 提供的上下文，从触发位置展开。',
    'showTrDrawer<T>(context, title: …, builder: …)':
        '显示侧边抽屉。默认宽度基准为 400，fromStart 为 true 时从阅读起始侧进入。',
    'showTrSheet<T>(context, title: …, builder: …)': '显示底部面板。与抽屉、自定义面板一样返回 Future<T?>。在 builder 内用 Navigator.pop(context, result) 回传结果，取消时为 null。',
  },
};

class GlobalApiPage extends StatefulWidget {
  const GlobalApiPage({super.key, required this.go});
  final ValueChanged<String> go;

  static bool matches(String query) {
    final keyword = query.trim().toLowerCase();
    return keyword.isNotEmpty &&
        _apiSections.entries.any(
          (section) =>
              section.key.contains(keyword) ||
              section.value.keys.any(
                (key) => key.toLowerCase().contains(keyword),
              ),
        );
  }

  @override
  State<GlobalApiPage> createState() => _GlobalApiPageState();
}

class _GlobalApiPageState extends State<GlobalApiPage> {
  final _source = rootBundle.loadString('lib/demos/global_api.dart');
  final _anchors = {
    for (final section in _apiSections.keys) section: GlobalKey(),
    '完整示例': GlobalKey(),
  };

  Widget _link(String label, VoidCallback onTap) => TrLink(label, onTap: onTap);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageHeading(
        '全局 API',
        '框架默认按窗口宽度自适应。需要统一修改整个应用时，在 MaterialApp 中配置主题，并用 builder 包住原有的 child。',
      ),
      TrColumn(
        key: const ValueKey('api-nav-links'),
        padding: const EdgeInsets.symmetric(vertical: 8),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: context.trAdaptive.space(8),
            runSpacing: context.trAdaptive.space(6),
            children: [
              for (final entry in _anchors.entries)
                _link(entry.key, () {
                  Scrollable.ensureVisible(
                    entry.value.currentContext!,
                    duration: context.feedbackTime,
                  );
                }),
            ],
          ),
        ],
      ),
      const _Snippet(
        'MaterialApp.builder',
        '''builder: (context, child) => TrAdaptiveScope(
  spacingScale: 1.1,
  lineHeightScale: 1.05,
  child: TrMotionScope(
    duration: const Duration(milliseconds: 300),
    child: child!,
  ),
),''',
      ),
      for (final section in _apiSections.entries) ...[
        _Heading(section.key, key: _anchors[section.key]),
        _Table(section.value),
      ],
      _Heading('完整示例', key: _anchors['完整示例']),
      FutureBuilder<String>(
        future: _source,
        builder: (_, snapshot) {
          if (snapshot.hasError) return const TrErrorLine('示例文件加载失败');
          if (!snapshot.hasData) return const TrBusy();
          return _Snippet('lib/main.dart', snapshot.data!);
        },
      ),
      const _Heading('相关示例'),
      TrColumn(
        key: const ValueKey('api-related-links'),
        padding: const EdgeInsets.symmetric(vertical: 8),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: context.trAdaptive.space(8),
            runSpacing: context.trAdaptive.space(6),
            children: [
              for (final id in [
                'adaptive',
                'column',
                'row',
                'text',
                'icon',
                'dialog',
                'drawer',
                'sheet',
                'toast',
              ])
                _link(catalog[id]!.title, () => widget.go(id)),
            ],
          ),
        ],
      ),
    ],
  );
}
