# TR Flutter UI

这是我在个人项目中自用的 Flutter UI 组件库，包名为 `tr_flutter_ui`。我把常用的控件、主题和交互整理在这里，方便在不同项目中复用。组件和 API 会随我的项目需求调整。

界面沿用 Codex 风格，采用灰阶表面、细边框、圆角与轻量动效，支持明暗主题、自定义主色和背景色。组件库独立运行，不依赖特定业务服务或状态管理框架。

**[在线示例与文档](https://timerunis.cn/trui/)** · [公开入口](lib/tr_flutter_ui.dart) · [组件目录与参数](example/lib/catalog.dart) · [示例源码](example/lib/demos) · [AI Agent 指南](example/assets/agent.md)

桌面组件预览可通过 `#/window_frame`、`#/menu_bar` 和 `#/system_tray` 打开。

## 组件目录

文档站包含 64 组通用 UI 组件和 3 个组合案例。每组均有可交互预览、可复制 Dart 源码和参数说明。顶部工具栏的调色板可以临时修改示例站背景色和强调色，方便检查不同颜色下的文本和图标对比度。

默认根据窗口逻辑宽度协调组件、图标、文字与留白尺寸。应用不需要逐个组件配置自适应。可用 `TrAdaptiveScope` 在 `MaterialApp.builder` 中集中设置比例，也能只覆盖局部区域。组件公开的尺寸参数仍是自定义基准值，会继续按对应比例缩放。

纵向通用内容使用 `TrColumn`，它默认提供四周 16px 自适应内边距和 12px 子项间距。单条信息、设置入口和可选项使用 `TrRow`。同一层留白由一个容器管理，卡片内的列可设 `padding: EdgeInsets.zero`，保留行自身内边距。纯排列使用 Flutter `Row`、`Column`，换行使用 `Wrap`。使用细节见在线文档的 [全局 API 页](https://timerunis.cn/trui/#/api)、`#/column` 和 `#/row`。表格列配置使用 `TrTableColumn<T>`。

| 分类 | 组件 |
| --- | --- |
| 基础 | 文字、长文本、分页长文本、图标、图片、按钮、文字链接、图标按钮 |
| 布局 | 纵向容器、自适应栅格、通用行容器、瀑布流、分割线 |
| 表单 | 输入框、长文本输入框、开关、复选框、日期选择、滑块、下拉选择、多选标签、单选组、搜索框、自动补全、密码框、时间选择、日期范围、数字步进器、评分、区间滑块、取色器 |
| 导航 | 分段选择、顶部栏、导航栏、面包屑、步骤条、分页、菜单行、弹出菜单、浮动导航、通用列表、快速滚动、回到顶部 |
| 展示 | 头像、标签、数据表格、数字徽标、卡片、折叠面板、时间线、树形列表、轮播 |
| 反馈 | 进度条、骨架屏、空状态、提示条、弹窗、抽屉、底部面板、轻提示、文字提示 |
| 桌面 | 自绘窗口边框、桌面菜单栏、系统托盘 |

### 响应式尺寸

自动比例在极窄手机宽度 360–420 逻辑像素间平滑过渡。窄屏组件和图标从 0.82 起步，间距从 0.8 起步，字号和字距从 0.94 起步。420–1280px 保持基准尺寸，宽屏在 1920px 达到 1.12、1.1 和 1.05，之后保持上限。`lineHeightScale` 默认 1，修改后会缩放显式行高，未指定行高的文字使用 1.2 基准。文字缩放继续遵从系统无障碍设置。常用操作目标在收窄时保持至少 44px。

应用根部可统一调整组件、图标、间距、字号、显式行高和字距比例。`iconScale` 省略时跟随组件比例。设为 `1` 可锁定一类参数为基准值，省略的类别仍按窗口宽度适配。`enabled: false` 会在该作用域内停用所有框架比例。Flutter 系统无障碍文字缩放仍然生效。

```dart
MaterialApp(
  builder: (context, child) => TrAdaptiveScope(
    componentScale: 1,
    iconScale: 1.05,
    spacingScale: 1.1,
    textScale: 1.05,
    lineHeightScale: 1.1,
    letterSpacingScale: 1,
    child: child ?? const SizedBox.shrink(),
  ),
)
```

框架组件中的自定义数值默认仍会缩放，例如 `TrIcon(size: 26)`。`TrIconSize.h1` 至 `h6` 提供 32、28、24、20、18、16 六种基准图标尺寸，默认使用 h5。需要固定尺寸时传 `adaptiveSize: false`，数值表示 Flutter 逻辑像素。自定义 Widget 可通过 `context.trAdaptive.iconSize(26)`、`space(16)`、`fontSize(18)` 和 `lineHeightValue(1.6)` 获取框架计算后的值。`trAdaptiveTextStyle(context, style)` 和 `trAdaptiveTextTheme(context, textTheme)` 可适配自定义 Widget 中的原生 Flutter 文字。

`TrText` 可选 `TrTextVariant.h1` 至 `h6` 六级标题，基准字号依次为 32、26、22、20、17、15，默认字重 600。常规角色还有 `body`、`label`、`caption`、`title` 和 `heading`。使用 `bold: true` 加粗、`bold: false` 设为常规字重，不需要创建 `TextStyle`。`style` 可继续调整颜色、字距和其他属性，字号、字距、字间距和行高仍会按全局配置缩放。省略 `variant` 时继承外层文字样式。

`TrLongText` 默认按 `2em` 为每个段落的首行留出缩进宽度，宽度随最终字号和系统文字缩放变化。可用 `indentEm` 调整宽度，用 `indentText` 在缩进区开头显示可选字符。字符不会决定缩进宽度，超出预留区域时会裁剪。`fontSize`、`lineHeight` 和 `paragraphSpacing` 分别控制组件内字号、行高倍数和段落间距。

```dart
const TrLongText(
  '每个非空行会作为一个段落。\n首行缩进宽度不依赖空格字形。',
  fontSize: 18,
  lineHeight: 1.7,
  paragraphSpacing: 16,
  indentEm: 2,
  indentText: '›',
)
```

### 浮动导航的液态玻璃

`TrFloatingFilters` 开启 `glass` 后可通过 `glassStyle` 调整镜片和背景。省略时保持原有效果。下面的示例增强折射并减弱彩边。

```dart
TrFloatingFilters(
  tabs,
  index,
  onSelected,
  glass: true,
  glassStyle: const TrLiquidGlassStyle(
    refractiveIndex: 1.8,
    dispersion: 2,
    blurSigma: 16,
  ),
  pageBuilder: buildPage,
)
```

拖动底栏或切换标签时可以看到文字和图标的折射。模拟折射率默认为 1.5，设为 1 可保留毛玻璃和镜片形变并关闭折射。还可调节中心放大、边缘宽度、边缘偏移、底色不透明度和镜片形变，详见[交互示例](example/lib/demos/filters.dart)。

### 分页阅读

`TrLongTextPager` 按可用宽高和文字样式分页，跨页续段不会重复缩进。外部通过 `TrLongTextPagerController` 管理当前页。默认只显示当前页正文，翻页方式由应用选择。

**旧代码迁移**　现在必须传入 `controller`。把组件的 `initialPage` 移到控制器构造函数。原 `paginationBuilder` 中的分页栏可以作为正文的兄弟组件，使用 `ListenableBuilder` 监听控制器。需要滑动翻页时，使用新的 `pagerBuilder`。

下面的示例用 `Expanded` 把两行描述之间的空间留给正文，并在每个滑动页面中设置内边距。组件在 `pageBuilder` 返回的正文实际放置的位置读取宽高，按扣除留白后的空间计算换行和页数。调整内边距时，组件会自动重新分页。

```dart
final pagerController = TrLongTextPagerController();

@override
void dispose() {
  pagerController.dispose();
  super.dispose();
}

Widget buildReader(String content) => TrColumn(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    const TrText('上方描述行'),
    Expanded(
      child: TrLongTextPager(
        text: content,
        controller: pagerController,
        fontSize: 18,
        lineHeight: 1.7,
        pagerBuilder: (context, page, pageCount, controller, pageBuilder) => PageView.builder(
          itemCount: pageCount,
          onPageChanged: (index) => controller.jumpToPage(index + 1),
          itemBuilder: (context, index) => Padding(
            padding: EdgeInsets.all(context.trAdaptive.space(16)),
            child: pageBuilder(context, index + 1),
          ),
        ),
      ),
    ),
    const TrText('下方描述行'),
  ],
);
```

每页正文应使用相同的有限宽高和排版设置。可以在 `pageBuilder` 返回的正文外包 `Padding` 或 `SafeArea`，也可以将正文放进页内 `Column` 的 `Expanded` 中，为页眉和页脚留出空间。浮在正文上方的 `Stack` 图层不会改变布局约束，需要另外预留空间。

`PageView` 的下标从 0 开始，`page` 和 `pageBuilder` 的页码从 1 开始。首帧用 `pagerBuilder` 提供的临时页数创建视图，让正文先完成布局。实际总页数随后通过控制器更新，切勿等 `isReady` 为 true 才构建正文。需要从按钮跳转到指定页时，用 Flutter 的 `PageController` 同步视图位置。[完整示例](example/lib/demos/long_text_pager.dart) 可以调节正文内边距，并演示滑动与外置 `TrPagination` 的双向联动。

控制器在布局完成后提供只读的 `pages` 列表和当前页信息 `currentPage`。用 `content.substring(range.start, range.end)` 可取出该页原文，`range.continuesParagraph` 表示该页是否从上一段中间开始。首次布局前、正文为空或空间不足时，`isReady` 为 false，`pageCount` 为 0，`currentPage` 为 null。

`TrText` 与自动前景色会在白色和深色文字之间选择 WCAG 对比度较高者，因此前景色由具体颜色值决定。示例站调色器显示两种前景色的实时对比度。文本 AA 比值参照 [WCAG 2.2 SC 1.4.3](https://www.w3.org/TR/WCAG22/#contrast-minimum)，图形对象比值参照 [SC 1.4.11](https://www.w3.org/TR/WCAG22/#non-text-contrast)。桌面组件沿用同一套主题与圆角。窗口拖动和系统按钮通过回调连接宿主的窗口管理接口。系统托盘通过 tray_manager 支持 Windows、macOS 和 Linux，浏览器示例使用页面内预览组件。

`TrAppBar` 默认遵循 Flutter 工具栏的 56 逻辑像素高度。需要响应当前作用域比例时，在构建 `Scaffold` 的位置使用 `TrAppBar.adaptive(context, ...)`，它会同步调整工具栏高度和 `preferredSize`。

`TrWindowFrame` 普通窗口默认使用固定的 8 个逻辑像素圆角。传入宿主的 `isMaximized` 后，最大化自动切成直角，还原后恢复 `borderRadius`。需要沿用原先的普通窗口外观时传 `borderRadius: BorderRadius.circular(12), adaptiveBorderRadius: true`。标题栏和按钮仍独立自适应。原生窗口裁切策略由宿主设置。

轻提示按内容确定宽高，默认底部居中停留 3 秒。使用页面上下文调用 `showTrToast(context, '已保存', alignment: Alignment.topRight, duration: const Duration(seconds: 2))`。默认 `padding` 左右 12、上下 10，`margin` 四周 16，均可修改并跟随间距比例。不同位置可以同时显示，同一位置的新提示会替换旧提示。用 `hideTrToast(context, alignment: Alignment.topRight)` 关闭指定位置，或用 `hideTrToast(context)` 清除最近的 `Overlay` 内全部轻提示。原先用于清除轻提示的 `ScaffoldMessenger.clearSnackBars()` 只管理原生提示条。可在 [轻提示示例](example/lib/demos/toast.dart) 中试用九个位置。

信息行使用 TrRow，即可统一标题、副标题、前后控件和行高：

```dart
TrRow(
  leading: const Icon(LucideIcons.history),
  title: const Text('最近浏览记录'),
  subtitle: const Text('只保存在这台设备上'),
  trailing: const Icon(LucideIcons.chevronRight),
  selected: isSelected,
  onTap: onSelect,
)
```

[登录表单](example/lib/demos/login.dart)、[偏好设置](example/lib/demos/settings.dart) 和 [数据列表](example/lib/demos/records.dart) 演示校验、联动、搜索、排序及分页。案例仅使用本地状态，不会连接服务器。登录演示请使用测试数据。

## 接入应用

使用 Flutter 3.50.2 和 Dart 3.14.2。在应用的 `pubspec.yaml` 中通过 GitHub 引用组件库。

```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.13.0
  tr_flutter_ui:
    git:
      url: https://github.com/TimeRunis/tr-flutter-ui.git
      ref: main

flutter:
  uses-material-design: true
```

需要固定版本时，可将 `ref` 换成具体的提交哈希。当前包版本号为 `0.1.9`，支持通过 `TrLiquidGlassStyle` 自定义浮动导航的玻璃效果，并修复了多选标签首次选中时文字颜色未更新的问题。以下示例假设两个项目目录同级。

```yaml
  tr_flutter_ui:
    path: ../tr-flutter-ui
```

在应用目录运行 `flutter pub get`。以下为可运行的 lib/main.dart，切换系统外观可查看深色主题。

```dart
import 'package:material_ui/material_ui.dart';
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
));
```

通过 `trTheme(primary: const Color(0xff23735e), background: const Color(0xfffcfcfc))` 指定主题。提供背景色时会根据亮度选择前景色与明暗模式。用 `context.ui` 获取语义颜色和文字样式。自定义主题可直接查看 [实现](lib/src/theme.dart)。

## 本地文档站

在本包根目录启动。已通过 `.fvmrc` 固定 Flutter 版本。如果直接使用对应版本的 Flutter，可以省略命令中的 `fvm`。

```powershell
fvm install 3.50.2
fvm flutter pub get
Set-Location example
fvm flutter pub get
fvm flutter run -d chrome
```

按 Ctrl+K 或 ⌘K 搜索中文名和 Dart 类型。路由包括 `#/start`、`#/design`、`#/examples`、`#/records` 和 `#/agent`。站点通过 Flutter 资源系统读取 example/lib/demos 与 example/assets/agent.md，预览与复制使用同一份示例。

## 检查与构建

从本包根目录执行以下命令。构建完成后，可用任意静态服务器托管 example/build/web 下的所有文件。预览地址为 [http://127.0.0.1:8176/](http://127.0.0.1:8176/)。

```powershell
fvm dart format --output=none --set-exit-if-changed lib test example/lib example/test
fvm flutter analyze --no-pub
fvm flutter test --no-pub
Set-Location example
fvm flutter test --no-pub
fvm flutter build web --release --no-pub --no-web-resources-cdn
python -m http.server 8176 --bind 127.0.0.1 --directory build/web
```

部署到 `https://timerunis.cn/trui/` 等子路径时，构建需指定对应前缀，并把整个 `build/web` 上传到该路径：

```powershell
fvm flutter build web --release --no-pub --no-web-resources-cdn --base-href /trui/
```

示例站包含 `example/web/.htaccess`，构建后会复制到 `build/web/.htaccess`。Apache 需要启用 `mod_mime` 和 `mod_rewrite`，并允许站点目录使用 `.htaccess`（`AllowOverride FileInfo` 或 `AllowOverride All`）。其中 `.wasm` 必须返回 `application/wasm`。如果服务器禁止 `.htaccess`，在虚拟主机中加入以下等效配置：

```apache
AddType application/wasm .wasm
RewriteEngine On
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule ^ index.html [L]
```

部署后可在浏览器开发者工具的 Network 中检查 `canvaskit/chromium/canvaskit.wasm`，响应类型应为 `application/wasm`，状态码应为 `200`。不要把使用 `--base-href /trui/` 构建的文件直接挂在站点根路径，构建前缀和 Apache URL 路径需要一致。

组件测试在 [test](test)，站点测试在 [example/test](example/test)。新增组件时同步更新公开导出、示例、目录元数据和测试。具体流程见 [AGENTS.md](AGENTS.md)。

## 资源与许可

- 文档站内置 Noto Sans SC 中文字体子集，采用 SIL Open Font License 1.1，见 [OFL.txt](example/assets/OFL.txt)。该字体仅由 example 加载。
- 图标通过 lucide_icons_flutter 和 Material 图标提供，依赖版本见 [pubspec.yaml](pubspec.yaml)。浮动筛选器使用随组件包注册的 [片段着色器](shaders/tab_lens.frag)。
- 系统托盘使用 tray_manager、nativeapi 与 nativeapi_flutter，采用 MIT 许可。系统托盘图标路径需由应用打包或提供绝对路径。
