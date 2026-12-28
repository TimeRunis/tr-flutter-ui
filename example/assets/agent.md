# TR Flutter UI 组件接入指南

本指南描述当前仓库源码。当前版本为 `0.1.5`，包含 `TrLongText.lineHeight` 和独立的 `TrLongTextPager`。新增的 `TrLongTextPagerController` 在当前仓库源码中，尚未包含于 `v0.1.5`。文档站的 `#/agent` 直接加载此文件。组件 API 以 `lib/tr_flutter_ui.dart` 和公开构造函数为准，示例与参数说明以 `example/lib/catalog.dart` 为索引，完整示例源码位于 `example/lib/demos/`。

## 开始前

- 先查看目标应用的 `pubspec.yaml`，确认 Flutter SDK 兼容；当前仓库使用 Flutter 3.50.2、Dart 3.14.2，依赖 `material_ui ^1.13.0`。
- 当前源码接入示例使用 `main` 分支。需要固定到已发布版本时可使用 `v0.1.5`：

  ```yaml
  dependencies:
    material_ui: ^1.13.0
    tr_flutter_ui:
      git:
        url: https://github.com/TimeRunis/tr-flutter-ui.git
        ref: v0.1.5
  ```

- 同级本地开发时可用 `path: ../tr-flutter-ui`。在应用目录运行 `flutter pub get`。更新依赖标签后应重新检查公开 API 与示例。
- 使用 `import 'package:material_ui/material_ui.dart';` 和 `import 'package:tr_flutter_ui/tr_flutter_ui.dart';`。组件库入口也导出 `LucideIcons`。遇到符号冲突可导入为 `tr` 并写 `tr.TrButton`。应用只能依赖公开入口，避免引用组件库的 `lib/src` 或示例代码。
- 在 `MaterialApp` 配置 `theme: trTheme()`、`darkTheme: trTheme(dark: true)` 和 `themeMode: ThemeMode.system`。可通过 `primary` 与 `background` 设置品牌强调色和画布色。日期与时间本地化还需配置 `GlobalMaterialLocalizations.delegates` 和 `supportedLocales`。
- 文档站顶部工具栏的调色板可以临时设置页面背景色和强调色，所有预览会即时重建主题。它只保存在当前页面会话，适合检查 TrText、TrIcon、按钮和徽标在不同背景色下的对比度计算。
- 大多数浮层需要有 `MaterialApp`、`Scaffold` 和可用的 `BuildContext`。滚动与布局控件需由父级提供有限宽度或高度，具体要求见下文。

## 文字、图标与布局

- 常规界面文本优先使用 `TrText`，默认按最近的纯色背景计算 WCAG 相对亮度对比度，并在白色与 `#202020` 之间选择对比度较高者。颜色名称或色相本身不能决定前景色，例如 `#00B2FF` 上 `#202020` 文字对比度约为 `6.84:1`，白字约为 `2.38:1`；更深的蓝或绿色则可能适合白字。WCAG 2.2 普通字号文字 AA 最低为 4.5:1，图形对象最低为 3:1，分别见 [SC 1.4.3](https://www.w3.org/TR/WCAG22/#contrast-minimum) 和 [SC 1.4.11](https://www.w3.org/TR/WCAG22/#non-text-contrast)。位于按钮、菜单项或其他状态色容器内时，传 `autoContrast: false` 继承外层颜色。渐变、图片或自绘背景可传 `background`；显式 `color` 或 `style.color` 优先。
- 阅读型内容使用 `TrLongText`。每个非空行作为一个段落，默认首行缩进 `2em`；`indentEm` 可自定义宽度，`indentParagraphs` 可关闭缩进。`indentText` 可选地在预留缩进区开头显示自定义字符，不影响缩进宽度，超出预留区时会裁剪。`fontSize`、`lineHeight` 和 `paragraphSpacing` 分别控制字号、行高倍数和段间距。组件只负责文本段落排版。
- 分页阅读使用 `TrLongTextPager`，排版参数与 `TrLongText` 一致。组件在 `pageBuilder` 返回的正文位置读取实际布局约束，按可用宽高和文字缩放重排，自动处理跨页续段。每页正文应使用相同的有限宽高和文字设置。可用 `Padding`、`SafeArea` 包住正文，或在页内 `Column` 中用 `Expanded` 分配上下描述行之间的剩余空间。示例写法为 `Padding(padding: EdgeInsets.all(context.trAdaptive.space(16)), child: pageBuilder(context, index + 1))`。无需再手动扣减同一份内边距。浮在正文上方的控件不会压缩其布局空间。
- 传入必填的 `controller: TrLongTextPagerController(initialPage: 1)`。在页面的 State 中创建并释放控制器，一个控制器同时只连接一个分页器。旧版的组件参数 `initialPage` 已移到控制器，旧 `paginationBuilder` 的内容移到组件外。默认只显示当前页正文。可用 `ListenableBuilder` 监听控制器并组合 `TrPagination`，通过 `jumpToPage`、`previousPage`、`nextPage` 导航。`hasPreviousPage` 和 `hasNextPage` 可用于禁用边界按钮。
- `page` 是从 1 开始的页码。布局完成后，控制器发布只读的 `pages` 列表和当前页信息 `currentPage`。每个 `TrLongTextPage` 的 `start` 和 `end` 是原文 UTF-16 偏移量，适用于 `text.substring(start, end)`，不含结束位置。`continuesParagraph` 表示该页从上一段中间开始。布局前、正文为空或空间不足时，`isReady` 为 false，`pageCount` 为 0，`currentPage` 为 null。重排后若页码超过总页数会回到最后一页。页码变化触发 `onPageChanged`，仅分页范围变化时监听控制器获取更新。
- 滑动翻页使用 `pagerBuilder: (context, page, pageCount, controller, pageBuilder) => ...`。在 `PageView.builder` 中把回调提供的 `pageCount` 传给 `itemCount`，按需调用 `pageBuilder(context, index + 1)` 构建正文。首次测量前回调使用临时页数以便布局初始页，布局后更新实际页数。即使 `controller.isReady` 为 false 也要构建正文，否则无法测量。滑动时调用 `controller.jumpToPage(index + 1)`。外部程序跳页时用 Flutter 的 `PageController` 同步到 `controller.page - 1`，注意避免在滑动回调中重复跳转。完整用法见 `example/lib/demos/long_text_pager.dart`。
- 使用 `TrIcon` 统一图标尺寸，默认 18px 并继承 `IconTheme` 颜色。`TrImage` 支持 `ImageProvider`，也有 `.asset`、`.network` 和 `.memory` 构造方式，统一图片裁切、圆角、加载占位和错误展示。
- `TrColumn` 用于带统一间距的纵向排布，默认 `spacing` 为 12。`TrGrid` 按有限宽度、`minWidth`、`gap` 和 `maxColumns` 计算栅格列数。
- `TrRow` 统一标题、副标题、首尾内容、内边距和最小行高。信息展示使用 `TrRow`，菜单选项使用 `TrMenuRow`。`TrDivider` 默认水平内缩 16px，线条上下分别留 16px，可调 `horizontalInset` 与 `spacing`。
- 通用展示组件保留 String 默认参数，并提供 Widget 自定义入口。常见名称包括 `titleWidget`、`labelWidget`、`labelWidgets`、`labelBuilder`、`messageWidget`、`hintWidget`、`itemBuilder`、`optionBuilder` 和 `fieldViewBuilder`。`TrTabs.labelBuilder` 接收下标、默认文本和选中状态，优先级高于 `labelWidgets`。`tabPaddingBuilder` 可依据每个标签的内容及可用宽度返回独立内边距，默认四周 2px。
- 框架控件默认按 Flutter 视图的逻辑宽度自适应组件尺寸、文字和间距。极窄手机的 360–420px 之间组件、间距和文字从 `.82`、`.8`、`.94` 平滑过渡到 `1`。420–1280px 保持基准尺寸。1280px 以上逐步增大，1920px 达到 `1.12`、`1.1`、`1.05` 后封顶。文字自适应会继续叠加 Flutter 系统无障碍文字缩放。常用交互目标会保持至少 44px。
- 需要锁定或微调某类默认比例时，在页面或局部子树外包 `TrAdaptiveScope`。未设置的类别仍根据宽度自适应。传 `1` 保留基准尺寸。自定义组件的原有 `size`、`padding`、`spacing` 等参数可以继续设置，这些值作为自适应前的基准。自定义 Widget 内部的尺寸由调用方处理。

  ```dart
  TrAdaptiveScope(
    componentScale: 1,
    spacingScale: 1.1,
    child: SettingsPanel(),
  )
  ```

- `TrGrid` 和 `TrMasonry` 会先适配最小列宽与间距，再根据剩余宽度计算列数。窄屏自定义标题或行内容仍应按可用空间配置 `Flexible`、`Expanded`、省略或换行。

## 操作、表单与选择

- 主操作使用 `TrButton('保存', onPressed: save, loading: busy)`。样式为 `TrButtonStyle.primary`、`secondary`、`ghost` 或 `danger`，可传 `foregroundColor`、`compact` 和 `labelWidget`。加载中会禁用重复提交。工具栏操作使用带无障碍提示的 `TrToolButton`；文字导航用 `TrLink`，路由和 URL 打开由应用处理。
- `TrInput` 支持 Form 校验、多行输入、键盘动作和自定义提示、标签及错误 Widget。`TrLongTextField` 提供适合长内容的多行输入区，默认最少 5 行、最多 8 行，超出后在字段内滚动。两者的 `controller` 与 `initialValue` 二选一。`TrSearchField`、`TrPasswordField` 使用必传 controller，由创建方释放。搜索字段可响应程序化 controller 更新，并提供清空操作。候选输入用 `TrAutocomplete<T>`，按需传 `fieldViewBuilder` 或 `optionsViewBuilder`。
- 即时开关用 `TrSwitch`，独立勾选用 `TrCheckbox`，单选用 `TrRadioGroup<T>` 或 `TrSelect<T>`，多选用 `TrMultiSelect<T>`。`TrSelect` 与 `TrMultiSelect` 的 `options` 都是 `Map<T, String>`，多选值是 `Set<T>`。多选可用 `maxSelected` 限制数量。
- 数值输入可用 `TrStepper`、`TrSlider`、`TrRangeSlider` 和 `TrRating`。`TrRating` 将 `onChanged` 设为 null 可只读。颜色编辑器 `TrColorPicker` 使用 `HSVColor`。
- `TrDatePicker`、`TrTimePicker`、`TrDateRangePicker` 都是受控组件，确认后才通过 `onChanged` 返回值，取消不更改外部状态。时间和日期的本地化取决于应用配置。应用负责时区、存储与日期业务规则。

## 列表、导航与展示

- 通用长列表用 `TrListView(itemCount: ..., itemBuilder: ...)`，默认 `lazy: true`，只按视口和缓存范围调用构建器。设 `lazy: false` 会预先创建所有条目的 Widget 配置。`TrFastScrollView(slivers: ...)` 适合组合 Sliver，懒加载由传入的 delegate 决定，例如 `SliverList.builder`。`controller` 可选；需要与 `TrBackToTop` 联动时，让两者共享同一个纵向 `ScrollController`。未传控制器时由 `TrFastScrollView` 内部创建。外部创建的控制器由应用负责释放。滚动条在滚动时显示，停止约 1 秒后淡出。
- 无限瀑布流 `TrMasonry` 需要有界宽高，按子项自然高度放入当前最短列。`lazy` 默认 true，设为 false 会预先创建全部条目的 Widget 配置。通过 `onLoadMore`、`hasMore`、`loading` 和 `error` 管理分页加载状态。宽度变化默认淡入，`animation` 可选 `fade`、`reflow` 或 `none`。已有 `CustomScrollView` 时用 `TrMasonrySliver`，它不创建自己的滚动视图，也支持 `lazy` 开关。
- `TrBackToTop` 需要与内部纵向滚动组件共用 `ScrollController`，默认超过 320px 显示按钮。可通过 `threshold`、`alignment`、`padding`、`duration`、`curve` 和 `buttonBuilder` 自定义。
- `TrNavigationBar` 与 `TrDestination` 表示受控的底部或侧边导航。短标签分段使用 `TrTabs`，宽度填充父级。`TrTabs.padding` 可调整轨道边缘留白，默认 5px，标签各自默认再留 2px。需要页面内容与底部浮动导航联动时使用 `TrFloatingFilters` 和 `TrFilterTab`，页面区域由父级尺寸决定，导航条填充父级可用宽度。可通过 `margin` 自定义导航条外边距，默认水平 12px、上 4px、下 14px，通过 `padding` 自定义玻璃表面与标签内容之间的内部留白，默认 7px。悬浮导航每个标签默认水平留白 4px、垂直留白 2px，标签之间默认间隔 8px。
- 层级路径用 `TrBreadcrumbs`，流程用 `TrSteps`，低频操作用 `TrPopupMenu<T>`。表格用 `TrTable<T>` 与 `TrTableColumn<T>`；可排序列由 `onSort` 通知应用，筛选、排序及分页数据由应用管理。分页 `TrPagination` 从 1 开始计数，窄于 280px 时自动隐藏首页和末页按钮。
- 层级数据用 `TrTree<T>` 和 `TrTreeNode<T>`。节点值应唯一，展开状态与选中值由父级分别维护。`TrAccordion` 同样是受控展开状态。时间线使用 `TrTimeline`，可滑动内容使用 `TrCarousel`，后者按用户滑动或按钮操作切换，不会自动轮播。
- 展示与反馈组件包括 `TrAvatar`、`TrPresenceDot`、`TrTag`、`TrBadge`、`TrCard`、`TrSkeleton`、`TrEmptyView`、`TrErrorLine`、`TrNotice`、`TrProgress` 和 `TrBusy`。`TrBadge` 默认按底色自动选择文字对比色，也可用 `foregroundColor` 覆盖。短时操作反馈使用 `showTrToast`。

## 弹窗与桌面

- 对话框使用 `showTrPanel` 或 `TrPanelDialog`。`TrPanelAnchor` 从 builder 提供触发位置上下文。危险操作可 `await showTrConfirm(...)`，仅在返回 true 后执行。
- 侧边面板使用 `showTrDrawer<T>`，底部面板使用 `showTrSheet<T>`。在 builder 子树中调用 `Navigator.pop(context, result)` 返回结果；关闭或取消通常返回 null。面板自带滚动。
- `TrTooltip` 用于非关键补充说明，重要操作仍应有可见标签。
- 桌面菜单使用 `TrMenuBar`、`TrMenuBarMenu` 和 `TrMenuBarAction`。快捷键通过 `shortcut` 注册，`shortcutLabel` 只负责显示文字，分组使用 `TrMenuBarAction.separator()`。
- `TrWindowFrame` 负责绘制标题栏、边框和窗口按钮，不调用系统窗口 API。应用需把拖动、最小化、最大化和关闭回调连接到宿主窗口管理库。组件本身需要有界尺寸。
- `TrSystemTray` 是 Windows、macOS、Linux 的原生托盘封装，`iconPath` 指向应用打包资源或绝对路径，菜单项用 `TrTrayMenuItem`。错误可通过 `onError` 接收。Web 示例用 `TrSystemTrayPreview`，它不会注册原生系统托盘。

## 状态、生命周期与动效

- 语义色通过 `context.ui` 读取，包括 `canvas`、`panel`、`soft`、`selected`、`line`、`ink`、`muted`、`success` 和 `danger`。强调色用 `context.accent`，选中底色用 `context.selectionTint`。
- `TrText` 在纯色背景下自动选择文字对比色，渐变、图片或复杂自绘背景可显式传 `background`。显式文字颜色和样式颜色具有更高优先级。
- 遵守 Flutter 系统文字缩放与减少动画设置。页面级动效可用 `TrMotionScope` 覆盖，时长读取 `context.motion` 与 `context.feedbackTime`。
- 打开的抽屉、面板、确认框、日期/时间选择器和提示条会跟随应用级主题更新。局部 `Theme` 等位于 Navigator 页面子树中的继承主题按打开时的 Flutter 标准捕获行为传入浮层。
- 组件的值与回调通常由父级维护。仅在 API 将回调声明为 nullable 时，传 null 表示不可操作。控制器、`FocusNode` 等由创建方释放；异步操作返回后先检查 `context.mounted` 或 State 的 `mounted`。
- 为图标操作提供无障碍提示，不能只靠颜色区分状态。自定义 Widget 尽量沿用父级颜色和文字样式，仍需由调用方验证其窄屏布局和读屏语义。

## 添加或更新组件

- 只把跨项目复用的 API 放在 `lib/src/`，并从 `lib/tr_flutter_ui.dart` 导出。路由、请求、存储、业务模型和权限由应用负责。
- 新建 `example/lib/demos/<id>.dart`，在 `example/lib/catalog.dart` 注册同一 `id`、中文名、类型、参数和 demo。文档站由 catalog 路由 `#/<id>`，复制的源码来自同一 demo 文件。检查预览、源码、重置和深链接。
- 公共参数变化时同步更新构造函数文档、catalog 参数、demo 和测试。更新、移除或更名公开 API 时同步检查本指南和 README。发布新版时按补丁版本步进更新根 `pubspec.yaml`、示例 lockfile 和 Git tag，并在这里更新对应发布版本。
- 测试需涵盖正常、禁用、边界和取消路径；交互复杂时覆盖键盘和无障碍语义。与布局有关的改动按需求检查明暗主题、窄屏和放大文字。新增组件的可变子树要对自定义 Widget 保持测试。

## 检查与构建

先在根目录及 `example/` 分别执行 `flutter pub get`。改动后从根目录运行：

```powershell
fvm dart format lib test example/lib example/test
fvm flutter analyze --no-pub
fvm flutter test --no-pub
Set-Location example
fvm flutter analyze --no-pub
fvm flutter test --no-pub
fvm flutter build web --release --no-pub --no-web-resources-cdn
```

部署到 `/trui/` 时额外传 `--base-href /trui/`。SDK 固定在 `.fvmrc`，也可直接调用相同版本的 Flutter，省略命令中的 `fvm`。

Apache 部署时上传完整的 `example/build/web`，包括 `.htaccess`。服务器需启用 `mod_mime` 和 `mod_rewrite`，并允许 `FileInfo` 覆盖。`.wasm` 响应必须是 `application/wasm`，未知路径回退到 `index.html`。构建前缀必须和 Apache 挂载路径一致，例如 `/trui/`。
