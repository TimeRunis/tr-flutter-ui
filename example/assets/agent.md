# TR Flutter UI 组件接入指南

## 开始前

- 先查看目标应用的 pubspec.yaml，再读组件库的 lib/tr_flutter_ui.dart 和 example/lib/catalog.dart。根据中文名称或 Dart 类型查找示例，以公开构造函数和现有测试为准。实现前先判断需求能否通过组合现有组件完成。
- 组件包名为 `tr_flutter_ui`，使用 Flutter 3.50.2、Dart 3.14.2 和 `material_ui ^1.13.0`。以目标 pubspec.yaml 的目录为基准配置 path，同级项目使用 `../tr-flutter-ui`。在应用目录执行 `flutter pub get`。
- 使用 `import 'package:material_ui/material_ui.dart';` 和 `import 'package:tr_flutter_ui/tr_flutter_ui.dart';`。后者导出 LucideIcons。遇到命名冲突可加 `as tr` 并通过 `tr.TrButton` 等类型调用。避免跨包引用 lib/src 或示例代码。
- 在 MaterialApp 中配置 `theme: trTheme()` 与 `darkTheme: trTheme(dark: true)`，用 themeMode 切换。可选 primary 与 background。中文界面配置 GlobalMaterialLocalizations.delegates 与 Locale('zh', 'CN')，日期和时间弹框将使用中文。
- 为控件提供 Material 与有界宽度。页面通常用 Scaffold 包裹。通过按钮上下文打开浮层或显示轻提示。

## 操作与布局

- 文字用 TrText；普通界面文字按背景自动选择对比色，按钮或列表项等需要继承状态色时设 autoContrast 为 false。图标用 TrIcon，默认 18px 并继承 IconTheme 颜色。图片用 TrImage，资源、网络和内存图像都可用，统一处理圆角、加载占位和错误状态。纵向堆叠用 TrColumn，默认子项间距为 12px。
- 主操作用 `TrButton('保存', onPressed: save, loading: busy)`，次操作用 TrButtonStyle.secondary，轻操作用 ghost，危险操作用 danger。需要固定文字色时传 foregroundColor；默认按填充色自动选择对比色。行内或对话框操作可设 compact: true。图标按钮用 `TrToolButton(LucideIcons.search, '搜索', openSearch)`，可传 foregroundColor 覆盖强调色。文字导航用 TrLink，可通过 underline 和 foregroundColor 调整链接样式。
- 展示型组件保留 String 默认参数，并提供 Widget 覆盖参数。标题常用 titleWidget，文案常用 labelWidget 或 messageWidget，菜单选项可用 itemBuilder、optionBuilder 或 labelBuilder，列表文案可用 labelWidgets。输入控件可用 hintWidget 和 labelWidget，自定义候选内容可用 fieldViewBuilder 或 optionsViewBuilder。适合组合图标、TrTag、TrBadge、富文本和自定义排版。传入覆盖 Widget 后由调用方负责该 Widget 内部排版，组件会尽量继承现有颜色与文字样式。
- 响应式布局用 TrGrid，指定 minWidth、gap 与 maxColumns。重复的信息行用 TrRow，统一管理标题、副标题、首尾内容、内边距、最小高度和选中背景；行间距用 Wrap、Column 或 ListView 控制。操作菜单行用 TrMenuRow，菜单分组使用 TrDivider。弹出菜单与下拉选择项使用 TrRow 统一内边距和 hover 高亮区域，hover 区域四周各内缩 4 像素。TrDivider 默认左右各留 16 像素边距、上下各留 16 像素间距，可通过 horizontalInset 与 spacing 调整。内容容器用 TrCard，按需设置 selected 和 onTap。收起详情用 TrAccordion，多个面板可共用一个展开下标。
- 无限瀑布流用 TrMasonry，需给有限高度；itemBuilder 返回自然高度的子项，并通过 onLoadMore、hasMore 与 loading 加载下一页。宽度变化默认淡入，animation 可设为 reflow 逐项重排或 none。已有 CustomScrollView（例如需要把页头、瀑布流和底部一起滚动）时改用 TrMasonrySliver：它接收同一套 itemBuilder / minWidth / gap / animation，但不自己拥有滚动视图。
- 操作菜单项使用 TrMenuRow，信息类行使用 TrRow。长列表使用 TrFastScrollView 并传入 slivers。controller 可选，适合与 TrBackToTop 等组件共用。滚动条在滚动时显示，停止操作 1 秒后渐隐。需要回到列表顶部时，让 TrBackToTop 与 TrFastScrollView 共用同一个 ScrollController，可用 threshold 控制按钮出现距离。滚动视图和 TrFloatingFilters 需要有限高度。

## 桌面窗口和托盘

- 桌面顶层菜单用 TrMenuBar、TrMenuBarMenu 和 TrMenuBarAction。菜单项可传 shortcut 注册快捷键，shortcutLabel 显示快捷键文字。分组间插入 TrMenuBarAction.separator()。
- 自绘桌面窗口用 TrWindowFrame。组件提供标题栏、边框和最小化、最大化、关闭按钮。onDragStart、onMinimize、onToggleMaximize 和 onClose 由应用连接到 window_manager 等窗口 API。child 需要位于有界高度内。
- 系统托盘用 TrSystemTray，iconPath 指向打包资源或绝对路径。Windows、macOS 和 Linux 使用 tray_manager 创建原生图标和菜单。组件不占据 Flutter 布局空间。网页预览用 TrSystemTrayPreview。系统托盘菜单是操作系统原生菜单，颜色和 hover 样式由系统控制。

## 表单与选择

- 普通文本用 TrInput，controller 与 initialValue 二选一。表单校验使用 Form 和 validator，多行输入设置 maxLines。密码用 TrPasswordField，搜索用 TrSearchField，输入候选用 TrAutocomplete<T>。参考 example/lib/demos/login.dart。
- 即时开关用 TrSwitch，独立选项用 TrCheckbox，三态勾选启用 tristate。单选用 TrRadioGroup<T> 或 TrSelect<T>，多选用 TrMultiSelect<T>。options 是 Map<T, String>，多选 value 为 Set<T>。设置联动参考 example/lib/demos/settings.dart。
- 整数步进用 TrStepper，连续数值用 TrSlider，区间用 TrRangeSlider，整星评分用 TrRating。颜色编辑用 TrColorPicker，值为 HSVColor。
- TrDatePicker 接收 DateTime?，TrTimePicker 接收 TimeOfDay?，TrDateRangePicker 接收 DateTimeRange?。空值显示 hint，选择器确认后才调用 onChanged。应用自行处理时区和持久化。

## 导航与展示

- 顶栏用 TrAppBar。普通底部和侧边导航用 TrNavigationBar 与 TrDestination，侧栏指定 Axis.vertical。短标签分段用 TrTabs，按钮保留 hover 反馈并在轨道内缩进 2 像素；TrFloatingFilters 的 hover 高亮也缩进 2 像素。层级路径用 TrBreadcrumbs，流程用 TrSteps，低频操作用 TrPopupMenu<T>。
- 表格用 TrTable<T> 和 TrTableColumn<T>，每列提供标签与单元格构建函数。指定 sortable 后在 onSort 中处理排序。同一数据集先筛选再排序再分页，改变筛选条件时重置页码。TrPagination 的页码从 1 开始，空列表隐藏分页。参考 example/lib/demos/records.dart。
- 层级数据用 TrTree<T> 和 TrTreeNode<T>，为每个节点分配唯一值，分别维护展开集合和选中值。按时间排列的记录用 TrTimeline，滑动展示多项内容用 TrCarousel。
- 头像用 TrAvatar 和 TrPresenceDot，状态用 TrTag 与 TrTone，数量用 TrBadge。数字为零时徽标自动隐藏。

## 反馈与浮层

- 加载占位用 TrSkeleton，等待用 TrBusy，可量化进度用 TrProgress，值在 0 到 1 之间。无数据用 TrEmptyView，可重试错误用 TrErrorLine。持续提示用 TrNotice，短反馈用 showTrToast，悬停说明用 TrTooltip。
- 对话框用 showTrPanel 与 TrPanelDialog，使用 TrPanelAnchor 时从 builder 获取触发上下文。需要确认的操作用 `await showTrConfirm(context, title, detail, action)`，返回 true 后再执行。
- 侧边面板用 showTrDrawer<T>，底部面板用 showTrSheet<T>。使用 builder 的上下文调用 Navigator.pop 返回选择值，取消会返回 null。面板内置滚动，内容适合用高度随内容变化的 Column。

## 视觉和状态

- 使用 context.ui 的 canvas、panel、soft、selected、line、ink、muted、success、danger。操作色用 context.accent，选中背景用 context.selectionTint。自定义主色时，trTheme 保留按钮填充色并调整前景色对比度。
- TrText 识别最近的 Material、ColoredBox、DecoratedBox 或 Ink 纯色背景；渐变、图片或自绘背景传 background。显式 color 或 style.color 优先。
- 优先采用 4 的倍数作为间距。菜单行圆角 12，输入框 13，卡片 16，弹窗 24。标题使用 ui.heading 和 ui.title，辅助文字用 ui.caption。保留系统字体缩放，给图标操作提供语义说明，状态同时用文字表达。
- 受控组件接收值和回调。可空操作回调传 null 表示禁用。页面管理异步任务与错误，提交时防止重复操作，失败保留用户输入。控制器与 FocusNode 由创建者释放，跨 await 后先检查 mounted。
- 使用 context.motion 和 context.feedbackTime，尊重系统减少动画设置。页面级时长可通过 TrMotionScope 覆盖。

## 增加组件和验收

- 仅将跨项目可复用的 API 放入 lib/src 并从 lib/tr_flutter_ui.dart 导出。路由、请求、存储、业务模型与权限由应用负责。具体流程放在 example 的“案例”分类。
- 在 example/lib/demos/<id>.dart 创建可独立编译的 Widget，在 example/lib/catalog.dart 注册同名 id、类型、示例和参数。站点从同一 Dart 文件加载可复制源码。检查 #/<id> 深链接、预览、重置和源码切换。
- 新交互补充对应测试，包括禁用、边界、空态、键盘行为与取消路径。覆盖明暗主题、320 像素宽度和放大文字。首次运行先在根目录和 example 中分别执行 `flutter pub get`。
- 根目录执行 `dart format lib test example/lib example/test`、`flutter analyze --no-pub` 和 `flutter test --no-pub`。进入 example 后执行 `flutter test --no-pub` 和 `flutter build web --release --no-pub --no-web-resources-cdn`。使用 FVM 时在命令前加 fvm。
