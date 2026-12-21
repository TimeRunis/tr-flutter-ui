import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

import 'demos/accordion.dart';
import 'demos/app_bar.dart';
import 'demos/autocomplete.dart';
import 'demos/avatar.dart';
import 'demos/badge.dart';
import 'demos/breadcrumbs.dart';
import 'demos/button.dart';
import 'demos/card.dart';
import 'demos/carousel.dart';
import 'demos/checkbox.dart';
import 'demos/color.dart';
import 'demos/date.dart';
import 'demos/date_range.dart';
import 'demos/dialog.dart';
import 'demos/divider.dart';
import 'demos/drawer.dart';
import 'demos/empty.dart';
import 'demos/filters.dart';
import 'demos/grid.dart';
import 'demos/input.dart';
import 'demos/link.dart';
import 'demos/login.dart';
import 'demos/masonry.dart';
import 'demos/menu.dart';
import 'demos/multi_select.dart';
import 'demos/navigation_bar.dart';
import 'demos/notice.dart';
import 'demos/pagination.dart';
import 'demos/password.dart';
import 'demos/popup.dart';
import 'demos/progress.dart';
import 'demos/radio.dart';
import 'demos/range_slider.dart';
import 'demos/rating.dart';
import 'demos/records.dart';
import 'demos/row.dart';
import 'demos/scroll.dart';
import 'demos/search.dart';
import 'demos/select.dart';
import 'demos/settings.dart';
import 'demos/sheet.dart';
import 'demos/skeleton.dart';
import 'demos/slider.dart';
import 'demos/stepper.dart';
import 'demos/steps.dart';
import 'demos/switch.dart';
import 'demos/table.dart';
import 'demos/tabs.dart';
import 'demos/tag.dart';
import 'demos/text.dart';
import 'demos/time.dart';
import 'demos/timeline.dart';
import 'demos/toast.dart';
import 'demos/tool_button.dart';
import 'demos/tooltip.dart';
import 'demos/tree.dart';
import 'demos/menu_bar.dart';
import 'demos/system_tray.dart';
import 'demos/window_frame.dart';

const groups = ['基础', '布局', '表单', '导航', '展示', '反馈', '桌面', '案例'];

class Entry {
  const Entry(
    this.id,
    this.group,
    this.title,
    this.api,
    this.icon,
    this.description,
    this.properties,
    this.demo,
  );
  final String id, group, title, api, description;
  final IconData icon;
  final Map<String, String> properties;
  final Widget demo;
  String get source => 'lib/demos/$id.dart';
  bool matches(String keyword) =>
      '$title $api $group $id ${properties.keys.join(' ')}'
          .toLowerCase()
          .contains(keyword.trim().toLowerCase());
}

const entries = [
  Entry(
    'button',
    '基础',
    '按钮',
    'TrButton',
    LucideIcons.mousePointerClick,
    '每个操作区保留一个主操作。点击新建可体验提交中的防重复点击。',
    {
      "label · String": "必填，使用简短的动作名称。",
      "onPressed · VoidCallback?": "必填，传 null 禁用。",
      "style · TrButtonStyle": "primary（默认）、secondary、ghost 或 danger。",
      "icon · IconData?": "可选的前置图标。",
      "foregroundColor · Color?": "可选，覆盖文字、图标与加载指示器的颜色；默认按填充色自动选择对比色。",
      "loading · bool": "默认 false，忙碌时禁用按钮并显示进度。",
    },
    ButtonDemo(),
  ),
  Entry(
    'text',
    '基础',
    '文字',
    'TrText',
    LucideIcons.type,
    '根据所在区域的纯色背景自动选择高对比文字色；渐变或图片背景可显式传入 background。',
    {
      "text · String": "必填，显示的文本。",
      "background · Color?":
          "文字所在背景色；省略时自动识别最近的 Material、ColoredBox、DecoratedBox 或 Ink 纯色背景。",
      "color · Color?": "自定义文字颜色，优先于自动对比色。",
      "style · TextStyle?": "继承 Text 的样式；style.color 同样优先于自动对比色。",
      "textAlign / maxLines / overflow": "与 Text 同名参数一致。",
      "semanticsLabel · String?": "可选的语义标签。",
    },
    TextDemo(),
  ),
  Entry(
    'input',
    '表单',
    '输入框',
    'TrInput',
    LucideIcons.textCursorInput,
    '支持表单校验、多行文本和键盘提交。试着留空保存，再填入显示名称。',
    {
      "hint / label · String?": "占位提示和浮动标签。",
      "controller / initialValue": "外部控制器和初始字符串二选一。",
      "icon / suffix": "前置 IconData 和尾部 Widget。",
      "onChanged / onSubmitted": "接收编辑或键盘提交的字符串。",
      "validator / error": "配合 Form 校验，或传入外部错误信息。",
      "maxLines / enabled": "默认单行、可编辑。",
    },
    InputDemo(),
  ),
  Entry(
    'avatar',
    '展示',
    '头像',
    'TrAvatar',
    LucideIcons.circleUserRound,
    '姓名首字符作为默认头像。个人使用圆形，群组传入图标后显示为圆角方形。',
    {
      "name · String": "必填，按字符生成稳定底色，空名称显示问号。",
      "size · double": "默认 36 逻辑像素。",
      "icon · IconData?": "群组图标，传入后改变裁剪形状。",
      "image / photo": "可传 ImageProvider 或自定义 Widget，photo 优先。",
      "TrPresenceDot(bool)": "叠放于头像右下角，true 表示在线。",
    },
    AvatarDemo(),
  ),
  Entry(
    'switch',
    '表单',
    '开关',
    'TrSwitch',
    LucideIcons.toggleRight,
    '适合即时生效的二元设置。整行可点击，关闭通知后下级设置会禁用。',
    {
      "label · String": "必填，说明开启后的行为。",
      "value · bool": "必填，当前状态由父组件维护。",
      "onChanged · ValueChanged<bool>?": "必填，传 null 禁用。",
      "subtitle · String?": "可选说明。",
    },
    SwitchDemo(),
  ),
  Entry(
    'tabs',
    '导航',
    '分段选择',
    'TrTabs',
    LucideIcons.panelsTopLeft,
    '单个背景轨道内的滑块式分段选择。等宽切换少量同级内容，选中状态由父组件维护。',
    {
      "labels · List<String>": "位置参数，传入简短标签。",
      "selected · int": "从 0 开始的选中下标。",
      "onSelect · ValueChanged<int>": "点击时更新选中下标和对应内容。",
    },
    TabsDemo(),
  ),
  Entry(
    'tag',
    '展示',
    '标签',
    'TrTag',
    LucideIcons.tag,
    '用短文本和图标表达状态。文字会随背景亮度调整对比度。',
    {
      "label · String": "必填，状态文本。",
      "icon · IconData?": "可选，显示在文本前面。",
      "tone · TrTone": "neutral（默认）、info、success 或 danger。",
    },
    TagDemo(),
  ),
  Entry(
    'checkbox',
    '表单',
    '复选框',
    'TrCheckbox',
    LucideIcons.squareCheck,
    '组合多项独立选择。全选行使用三态表示只选中了部分项目。',
    {
      "label · String": "必填，点击文字也可切换。",
      "value · bool?": "必填，仅三态允许 null。",
      "tristate · bool": "默认 false。设为 true 可显示部分选中。",
      "onChanged · ValueChanged<bool?>?": "必填，传 null 禁用。",
    },
    CheckboxDemo(),
  ),
  Entry(
    'progress',
    '反馈',
    '进度条',
    'TrProgress',
    LucideIcons.chartNoAxesColumn,
    '已知总量时显示百分比，等待响应时省略进度值。拖动下方滑块查看变化。',
    {
      "value · double?": "范围 0 到 1，null 表示进度未知。",
      "label · String?": "显示任务名和可计算的百分比。",
      "TrBusy(size: 20)": "同类圆形等待指示器，默认直径 20。",
    },
    ProgressDemo(),
  ),
  Entry(
    'date',
    '表单',
    '日期选择',
    'TrDatePicker',
    LucideIcons.calendarDays,
    '打开日历选择日期。选择结果由页面保存，取消时保持原值。',
    {
      "value · DateTime?": "必填，null 表示尚未选择。",
      "onChanged · ValueChanged<DateTime>?": "必填，传 null 禁用。",
      "firstDate / lastDate": "可选区间包含两端。默认从 1900 年到 2100 年。",
      "format / hint": "支持自定义日期显示方式与空值提示。",
    },
    DateDemo(),
  ),
  Entry(
    'grid',
    '布局',
    '自适应栅格',
    'TrGrid',
    LucideIcons.layoutGrid,
    '按可用宽度计算列数，缩窄窗口查看自动换行。每个单元格可以有不同高度。',
    {
      "children · List<Widget>": "必填，按行排列。父容器需提供有限宽度。",
      "minWidth · double": "期望最小列宽，默认 200。宽度不足时改为单列。",
      "gap · double": "行间距和列间距，默认 16。",
      "maxColumns · int": "最多列数，默认 4。",
    },
    GridDemo(),
  ),
  Entry(
    'masonry',
    '布局',
    '瀑布流',
    'TrMasonry',
    LucideIcons.layoutTemplate,
    '按可用宽度分列，不同高度的子项自动进入最短列。切换宽度查看过渡，滚动到底部会分页加载，最多三页。',
    {
      "itemCount / itemBuilder": "必填，当前已加载的条目数量与构建器。",
      "minWidth / maxColumns / gap": "期望最小列宽、最大列数与间距；父容器需提供有限宽高。",
      "onLoadMore / hasMore / loading": "接近底部时触发加载；loading 期间显示进度条且不重复触发。",
      "error / onRetry": "加载下一页失败时显示错误行与重试。",
      "empty / endLabel": "空态与全部加载完的提示，endLabel 传 null 可隐藏。",
      "padding / controller / physics / loadMoreThreshold":
          "滚动与布局的可选配置；阈值默认 240。",
      "animation · TrMasonryAnimation":
          "fade（默认，列数变化时淡入）、reflow（子项从旧位置滑到新位置）或 none。",
    },
    MasonryDemo(),
  ),
  Entry(
    'table',
    '展示',
    '数据表格',
    'TrTable',
    LucideIcons.table2,
    '点击“数量”切换升降序。列可返回任意组件，宽表可横向滚动。',
    {
      "columns · List<TrColumn<T>>":
          "必填，每列传入标题和单元格构建方法。sortable 启用排序，numeric 让数字靠右。",
      "rows · List<T>": "必填，传入当前页的数据。",
      "onSort / sortColumnIndex / sortAscending": "回调给出列下标和升序标记，排序由调用方执行。",
      "empty · Widget": "空数据时显示的内容。",
    },
    TableDemo(),
  ),
  Entry(
    'slider',
    '表单',
    '滑块',
    'TrSlider',
    LucideIcons.slidersHorizontal,
    '拖动选择一个范围内的数值。界面即时预览，在松手时保存最终值。',
    {
      "value · double": "必填，必须在范围内。",
      "min / max · double": "默认 0 到 1。",
      "divisions · int?": "等分段数，省略时连续变化。",
      "label · String?": "拖动时显示的文本。",
      "onChanged / onChangeEnd": "前者必填，传 null 禁用。后者在一次操作结束时触发。",
    },
    SliderDemo(),
  ),
  Entry(
    'link',
    '基础',
    '文字链接',
    'TrLink',
    LucideIcons.link,
    '用于正文附近的次级导航，路由跳转或打开 URL 由上层实现。',
    {
      "label · String": "必填，说明目标位置。",
      "onTap · VoidCallback?": "必填，传 null 禁用。",
      "icon · IconData?": "可选尾部图标。",
    },
    LinkDemo(),
  ),
  Entry(
    'tool_button',
    '基础',
    '图标按钮',
    'TrToolButton',
    LucideIcons.pointer,
    '工具栏里的紧凑操作。悬停或长按查看提示，试着切换星标。',
    {
      "icon · IconData": "必填，建议使用 LucideIcons。",
      "hint · String": "必填，工具提示与读屏名称。",
      "onTap · VoidCallback?": "必填，传 null 禁用。",
      "size · double": "默认图标 19，最小点击区域 44。",
    },
    ToolButtonDemo(),
  ),
  Entry(
    'divider',
    '布局',
    '分割线',
    'TrDivider',
    LucideIcons.minus,
    '用细线划分相邻区域，可在中间插入说明。',
    {
      "label · String?": "省略时显示连续横线。",
      "spacing · double": "上下留白各 16，可设为 0。",
      "horizontalInset · double": "左右留白各 16，可设为 0。",
    },
    DividerDemo(),
  ),
  Entry(
    'row',
    '布局',
    '通用行容器',
    'TrRow',
    LucideIcons.panelTop,
    '统一单行内容的内边距、最小高度、标题副标题层级与首尾对齐。点击查看选中状态。',
    {
      "title · Widget": "必填，主内容，可传入任意 Widget。",
      "subtitle · Widget?": "可选，显示在主标题下方。",
      "leading / trailing · Widget?": "可选，分别放在行首和行尾。",
      "padding · EdgeInsetsGeometry": "内边距，默认为左右 12、上下 10。",
      "spacing · double": "首尾区域和内容之间的间距，默认 12。",
      "minHeight · double": "最小行高，默认 64。",
      "selected / enabled · bool": "当前选中状态和是否允许点击。",
      "onTap · VoidCallback?": "点击整行触发，传 null 时禁用点击。",
      "borderRadius / backgroundColor / borderColor": "自定义圆角、背景和边框颜色。",
    },
    RowDemo(),
  ),
  Entry(
    'app_bar',
    '导航',
    '顶部栏',
    'TrAppBar',
    LucideIcons.panelTop,
    '放在 Scaffold.appBar 中，提供页面标题、返回入口和常用操作。',
    {
      "title · String": "必填，过长时自动省略。",
      "leading · Widget?": "可选的前置按钮。",
      "actions · List<Widget>": "右侧操作区，次要操作可用 TrPopupMenu 收纳。",
      "automaticallyImplyLeading · bool": "默认根据页面路由决定是否显示返回按钮。",
    },
    AppBarDemo(),
  ),
  Entry(
    'navigation_bar',
    '导航',
    '导航栏',
    'TrNavigationBar',
    LucideIcons.panelBottom,
    '为同级页面提供横向底栏或纵向侧栏。两个方向可以共享同一选中状态。',
    {
      "items · List<TrDestination>": "必填，每项提供短标签和图标。",
      "index · int": "必填，当前选中项的下标。",
      "onChanged · ValueChanged<int>": "必填，点击时更新目标页面。",
      "axis · Axis": "默认 horizontal，侧边栏使用 vertical。",
    },
    NavigationBarDemo(),
  ),
  Entry(
    'breadcrumbs',
    '导航',
    '面包屑',
    'TrBreadcrumbs',
    LucideIcons.chevronRight,
    '展示层级路径，末项表示当前位置。试着点按任意上级目录。',
    {
      "labels · List<String>": "必填，从根目录到当前页的有序名称。",
      "onTap · ValueChanged<int>?": "返回被点击的父级下标，省略时只展示路径。",
    },
    BreadcrumbsDemo(),
  ),
  Entry(
    'steps',
    '导航',
    '步骤条',
    'TrSteps',
    LucideIcons.listOrdered,
    '展示有顺序的流程，点击任意步骤设为当前项。',
    {
      "labels · List<String>": "必填，至少一个步骤，依次显示。",
      "current · int": "必填，从 0 开始。此前的项会显示为完成。",
      "onChanged · ValueChanged<int>?": "传入时允许切换，省略时只读。",
    },
    StepsDemo(),
  ),
  Entry(
    'pagination',
    '导航',
    '分页',
    'TrPagination',
    LucideIcons.chevronsRight,
    '页码从 1 开始，自动处理边界。宽度小于 280 时只显示前后翻页按钮。',
    {
      "page · int": "必填，当前页。",
      "pageCount · int": "必填，总页数，至少 1 页。",
      "onChanged · ValueChanged<int>?": "必填，接收目标页码，传 null 禁用。",
    },
    PaginationDemo(),
  ),
  Entry(
    'menu',
    '导航',
    '菜单行',
    'TrMenuRow',
    LucideIcons.list,
    '统一设置列表的图标、点击区域和悬停圆角。危险操作使用独立颜色并二次确认。',
    {
      "title · String": "必填，操作名称。",
      "leading / trailing / subtitle": "可选 Widget，行首、行尾和说明。",
      "enabled / destructive": "默认可用，默认使用普通文字色。",
      "onTap · VoidCallback?": "行点击回调。",
    },
    MenuDemo(),
  ),
  Entry(
    'popup',
    '导航',
    '弹出菜单',
    'TrPopupMenu',
    LucideIcons.ellipsis,
    '把低频操作收纳到有统一内缩和圆角 hover 高亮的菜单中。禁用的条目仍会显示。',
    {
      "items · Map<T, String>": "必填，从选项值到操作名称的映射。",
      "onSelected · ValueChanged<T>?": "必填，选择后返回键，传 null 禁用。",
      "disabled · Set<T>": "不能选择的键。",
      "icon / tooltip": "触发按钮的图标和提示。",
    },
    PopupDemo(),
  ),
  Entry(
    'filters',
    '导航',
    '浮动导航',
    'TrFloatingFilters',
    LucideIcons.panelBottom,
    '点击底栏或左右拖动切换内容。放在有界高度内，为列表底部留出导航空间。',
    {
      "tabs · List<TrFilterTab>": "位置参数，包含标题、图标和可选的 badge。",
      "index / select": "选中下标和落定后的回调。",
      "pageBuilder · IndexedWidgetBuilder": "必填，按下标构建页面。",
      "glass · bool": "必填，开启玻璃效果。减少动画时停用折射动画。",
    },
    FiltersDemo(),
  ),
  Entry(
    'window_frame',
    '桌面',
    '自绘窗口边框',
    'TrWindowFrame',
    LucideIcons.appWindow,
    '提供桌面标题栏、细边框和最小化、最大化、关闭按钮。窗口拖动和系统操作由宿主应用接入。',
    {
      "title · String": "必填，显示在标题栏左侧。",
      "child · Widget": "必填，窗口内容，需要放在有界高度内。",
      "leading / actions": "可选，标题图标与附加操作。",
      "isMaximized": "控制最大化与还原图标。",
      "onDragStart / onMinimize / onToggleMaximize / onClose": "连接宿主应用的窗口管理接口。",
    },
    WindowFrameDemo(),
  ),
  Entry(
    'menu_bar',
    '桌面',
    '桌面菜单栏',
    'TrMenuBar',
    LucideIcons.menu,
    '提供桌面应用常见的顶层菜单、键盘导航、快捷键注册和快捷键文字提示。',
    {
      "menus · List<TrMenuBarMenu>": "必填，每项对应一个顶层菜单。",
      "TrMenuBarMenu.items": "使用 TrMenuBarAction 定义命令，也可插入 separator。",
      "shortcut · MenuSerializableShortcut?": "可选，注册键盘快捷键。",
      "shortcutLabel · String?": "可选，显示给用户的快捷键文字。",
    },
    MenuBarDemo(),
  ),
  Entry(
    'system_tray',
    '桌面',
    '系统托盘',
    'TrSystemTray',
    LucideIcons.panelBottomOpen,
    '在 Windows、macOS 和 Linux 注册系统托盘图标与原生菜单，并提供可交互的页面预览。',
    {
      "iconPath · String": "必填，打包资源路径或绝对文件路径，支持 PNG 与 ICO。",
      "tooltip · String": "悬停托盘图标时显示的文字。",
      "items · List<TrTrayMenuItem>": "原生菜单操作，可通过 separator() 插入分隔线。",
      "onError": "可选，接收图标和原生托盘初始化错误。",
    },
    SystemTrayDemo(),
  ),
  Entry(
    'scroll',
    '导航',
    '快速滚动',
    'TrFastScrollView',
    LucideIcons.listOrdered,
    '适合长列表。滚动时显示滚动条，停止操作 1 秒后淡出，侧边留出独立操作区。',
    {"slivers · List<Widget>": "必填，传入 SliverList 等 sliver。组件内部管理滚动控制器。"},
    ScrollDemo(),
  ),
  Entry(
    'select',
    '表单',
    '下拉选择',
    'TrSelect',
    LucideIcons.chevronDown,
    '在统一行容器留白的菜单中完成单选。选项键用于保存，标签用于展示。',
    {
      "options · Map<T, String>": "必填，选项为空时自动禁用。",
      "value · T?": "必填，传入选项的键或 null。",
      "hint · String": "未选中时显示，默认“请选择”。",
      "onChanged · ValueChanged<T>?": "必填，传 null 禁用。",
    },
    SelectDemo(),
  ),
  Entry(
    'multi_select',
    '表单',
    '多选标签',
    'TrMultiSelect',
    LucideIcons.listChecks,
    '点击标签添加或移除选项。此示例最多选择两项。',
    {
      "options · Map<T, String>": "必填，使用稳定的键和显示标签。",
      "value · Set<T>": "必填，当前选中键的集合。",
      "onChanged · ValueChanged<Set<T>>?": "必填，返回新集合，传 null 禁用。",
      "maxSelected · int?": "达到上限后禁用其余选项。默认不限。",
    },
    MultiSelectDemo(),
  ),
  Entry(
    'radio',
    '表单',
    '单选组',
    'TrRadioGroup',
    LucideIcons.circleDot,
    '从少量可见选项中选择一项。支持方向键切换。',
    {
      "options · Map<T, String>": "必填，按映射顺序展示。",
      "value · T?": "必填，可以为 null 表示尚未选择。",
      "onChanged · ValueChanged<T>?": "必填，传 null 禁用整组。",
    },
    RadioDemo(),
  ),
  Entry(
    'search',
    '表单',
    '搜索框',
    'TrSearchField',
    LucideIcons.search,
    '输入关键词筛选项目。末尾清空按钮会同步输入框和结果。',
    {
      "controller · TextEditingController": "必填，外部控制输入和释放资源。",
      "hint · String": "默认“搜索”。",
      "onChanged / onSubmitted": "用户输入或清除时通知变更，搜索键提交。",
      "trailing · Widget?": "仅在文本为空时显示。",
      "focusNode · FocusNode?": "外部管理焦点和快捷键。",
    },
    SearchDemo(),
  ),
  Entry(
    'autocomplete',
    '表单',
    '自动补全',
    'TrAutocomplete',
    LucideIcons.listFilter,
    '输入“上”查找城市。用方向键高亮候选项，按回车确认。',
    {
      "optionsBuilder · AutocompleteOptionsBuilder<T>":
          "必填，根据 TextEditingValue 返回同步或异步选项。",
      "onSelected · ValueChanged<T>": "必填，点击或按回车选定候选项。",
      "displayStringForOption": "从选项生成显示文本，默认调用 toString()。",
      "hint / initialValue": "占位提示和初始字符串。",
      "optionsMaxHeight · double": "候选列表最大高度，默认 240。",
    },
    AutocompleteDemo(),
  ),
  Entry(
    'password',
    '表单',
    '密码框',
    'TrPasswordField',
    LucideIcons.lockKeyhole,
    '密码默认隐藏。使用尾部按钮切换可见性，按回车体验提交。示例不发送或存储输入。',
    {
      "controller · TextEditingController": "必填，由创建者释放。",
      "onSubmit · VoidCallback": "必填，完成键触发。",
      "enabled · bool": "默认 true。",
      "newPassword / next": "配置注册密码提示或跳至下一项。",
      "hint · String?": "自定义占位提示。",
    },
    PasswordDemo(),
  ),
  Entry(
    'time',
    '表单',
    '时间选择',
    'TrTimePicker',
    LucideIcons.clock,
    '选择小时和分钟，显示格式跟随系统时间偏好和当前语言。',
    {
      "value · TimeOfDay?": "必填，null 时显示占位提示。",
      "onChanged · ValueChanged<TimeOfDay>?": "必填，确认后返回时间。传 null 禁用。",
      "hint · String": "默认“选择时间”。",
    },
    TimeDemo(),
  ),
  Entry(
    'date_range',
    '表单',
    '日期范围',
    'TrDateRangePicker',
    LucideIcons.calendarRange,
    '选择开始和结束日期，可在日历模式和键盘输入之间切换。',
    {
      "value · DateTimeRange?": "必填，起止日期可以相同。",
      "onChanged · ValueChanged<DateTimeRange>?": "必填，确认后返回区间。传 null 禁用。",
      "firstDate / lastDate": "可选日期边界，包含起止日期。",
      "hint · String": "默认“选择日期范围”。",
    },
    DateRangeDemo(),
  ),
  Entry(
    'stepper',
    '表单',
    '数字步进器',
    'TrStepper',
    LucideIcons.plus,
    '按指定步长增减整数。达到上下限时会禁用对应按钮。',
    {
      "value · int": "必填，当前值需在范围内。",
      "min / max / step": "默认从 0 到 100，步长为 1。",
      "onChanged · ValueChanged<int>?": "必填，传 null 禁用。",
      "label · String?": "为读屏提供所操作的对象名称。",
    },
    StepperDemo(),
  ),
  Entry(
    'rating',
    '表单',
    '评分',
    'TrRating',
    LucideIcons.star,
    '选择整星评分。将回调设为空即可展示只读评分。',
    {
      "value · int": "必填，0 表示未评分。",
      "count · int": "星星总数，默认为 5。",
      "onChanged · ValueChanged<int>?": "必填，返回 1 到 count，传 null 只读。",
    },
    RatingDemo(),
  ),
  Entry(
    'range_slider',
    '表单',
    '区间滑块',
    'TrRangeSlider',
    LucideIcons.slidersHorizontal,
    '拖动两个端点设置上下限，适合数值范围筛选。',
    {
      "values · RangeValues": "必填，起点不超过终点。",
      "min / max · double": "默认范围为 0 至 1。",
      "divisions / labels": "可选的等分段数和拖动提示。",
      "onChanged / onChangeEnd": "前者必填，传 null 禁用。后者用于拖动结束后提交。",
    },
    RangeSliderDemo(),
  ),
  Entry(
    'color',
    '表单',
    '取色器',
    'TrColorPicker',
    LucideIcons.pipette,
    '拖动色相条和明度面板，预览当前颜色。用 HSV 值保留灰度下的色相。',
    {
      "value · HSVColor": "必填，调色面板当前值。",
      "onChanged · ValueChanged<HSVColor>": "必填，点击或拖动时连续回传。",
    },
    ColorDemo(),
  ),
  Entry(
    'badge',
    '展示',
    '数字徽标',
    'TrBadge',
    LucideIcons.bellDot,
    '用紧凑数字显示数量。大于 99 时缩写，读屏保留完整数字。',
    {"count · int": "必填，小于等于 0 时隐藏。"},
    BadgeDemo(),
  ),
  Entry(
    'card',
    '展示',
    '卡片',
    'TrCard',
    LucideIcons.panelsTopLeft,
    '按需组合标题、正文和状态。点击选择当前工作区。',
    {
      "child · Widget": "必填，卡片内容。",
      "padding · EdgeInsetsGeometry": "默认四周 16。",
      "selected · bool": "默认 false，选中时使用主题色和选中底色。",
      "onTap · VoidCallback?": "省略时展示静态内容。",
    },
    CardDemo(),
  ),
  Entry(
    'accordion',
    '展示',
    '折叠面板',
    'TrAccordion',
    LucideIcons.chevronsUpDown,
    '点按标题展开详细内容。折叠后仍保留子组件状态。',
    {
      "title · String": "必填，标题行。",
      "child · Widget": "必填，展开的内容。",
      "expanded · bool": "必填，由父组件维护，可组合成互斥面板。",
      "onChanged · ValueChanged<bool>?": "必填，传 null 禁用。",
    },
    AccordionDemo(),
  ),
  Entry(
    'timeline',
    '展示',
    '时间线',
    'TrTimeline',
    LucideIcons.list,
    '按顺序展示多条记录，高亮当前节点。每个节点都可以使用自定义内容。',
    {
      "children · List<Widget>": "必填，按展示顺序提供。",
      "current · int?": "从 0 开始的高亮节点，默认不高亮。",
    },
    TimelineDemo(),
  ),
  Entry(
    'tree',
    '展示',
    '树形列表',
    'TrTree',
    LucideIcons.folderTree,
    '展示有层级的数据。点击箭头展开和折叠，点击名称选择节点。',
    {
      "nodes · List<TrTreeNode<T>>": "必填，每个节点传入唯一值、名称，可选 children 和 icon。",
      "expanded · Set<T>": "必填，当前展开节点的值。",
      "onExpanded · ValueChanged<Set<T>>": "必填，切换后返回新集合。",
      "selected / onSelected": "可选的单选状态和对应回调。",
    },
    TreeDemo(),
  ),
  Entry(
    'carousel',
    '展示',
    '轮播',
    'TrCarousel',
    LucideIcons.galleryHorizontal,
    '左右滑动或点击箭头浏览内容。默认停留在当前页，首尾页禁用越界操作。',
    {
      "children · List<Widget>": "必填，每个子组件占一页，空列表隐藏控件。",
      "height · double": "内容高度，默认 176，不含下方翻页按钮。",
      "initialPage · int": "初次显示的下标，默认 0。",
      "onChanged · ValueChanged<int>?": "页面切换时回传新下标。",
    },
    CarouselDemo(),
  ),
  Entry(
    'skeleton',
    '反馈',
    '骨架屏',
    'TrSkeleton',
    LucideIcons.rectangleHorizontal,
    '用接近真实内容尺寸的占位块预留空间。加载完成后替换整个区块。',
    {
      "width · double?": "宽度，默认占满父级可用宽度。",
      "height · double": "高度，默认 14。",
      "radius · double": "圆角半径，默认 8。",
      "可访问性": "占位块自动跳过读屏，在外层标记加载状态。",
    },
    SkeletonDemo(),
  ),
  Entry(
    'empty',
    '反馈',
    '空状态',
    'TrEmptyView',
    LucideIcons.inbox,
    '区分无数据和加载失败。提供明确的下一步操作，或在错误行内重试。',
    {
      "title · String": "必填，居中显示。",
      "icon / hint / action": "可替换收件箱图标，补充说明和操作。",
      "TrErrorLine(text, retry: …)": "展示错误，可选重试回调。",
    },
    EmptyDemo(),
  ),
  Entry(
    'notice',
    '反馈',
    '提示条',
    'TrNotice',
    LucideIcons.info,
    '把需要保留的信息放在操作附近。点击关闭移除提示。',
    {
      "message · String": "必填，支持多行。",
      "tone · TrTone": "默认 info，也可用 neutral、success 和 danger。",
      "onClose · VoidCallback?": "传入时显示关闭按钮，外部负责隐藏。",
    },
    NoticeDemo(),
  ),
  Entry(
    'dialog',
    '反馈',
    '弹窗',
    'TrPanelDialog',
    LucideIcons.panelsRightBottom,
    '用轻量面板承载短表单。将触发按钮包在 TrPanelAnchor 中，可以从点击位置展开。',
    {
      "TrPanelDialog(title, body)": "必填标题和内容，面板最大宽度 420。",
      "showTrPanel<T>": "传入 context 和 builder，await 返回 T?。",
      "TrPanelAnchor.builder": "用 builder 的上下文作为触发位置。",
      "showTrConfirm(context, title, detail, action)": "危险操作确认，取消或点遮罩返回 false。",
    },
    DialogDemo(),
  ),
  Entry(
    'drawer',
    '反馈',
    '抽屉',
    'showTrDrawer',
    LucideIcons.panelRight,
    '从屏幕一侧滑入。可在内容中返回选择结果，也可以点击遮罩取消。',
    {
      "context / title / builder": "必填，页面上下文、标题和内容构建方法。内容区域自动滚动。",
      "width · double": "默认 400，最大不超过屏幕宽度。",
      "fromStart · bool": "默认 false，设为 true 时从阅读方向起始侧进入。",
      "Future<T?>": "通过 Navigator.pop 返回值，取消时为 null。",
    },
    DrawerDemo(),
  ),
  Entry(
    'sheet',
    '反馈',
    '底部面板',
    'showTrSheet',
    LucideIcons.panelBottom,
    '从底部展示轻量操作列表。选择一个选项或向下拖动关闭。',
    {
      "context / title / builder": "必填，页面上下文、标题和滚动内容构建方法。",
      "Future<T?>": "通过 Navigator.pop 返回结果，取消时为 null。",
    },
    SheetDemo(),
  ),
  Entry(
    'toast',
    '反馈',
    '轻提示',
    'showTrToast',
    LucideIcons.messageSquare,
    '短暂反馈操作结果。需要用户持续关注时使用提示条。',
    {
      "context · BuildContext": "必填，位于 ScaffoldMessenger 下。",
      "message · String": "必填，默认显示 3 秒。",
      "action · SnackBarAction?": "可选的撤销或其他快捷操作。",
    },
    ToastDemo(),
  ),
  Entry(
    'tooltip',
    '反馈',
    '文字提示',
    'TrTooltip',
    LucideIcons.info,
    '悬停或长按查看补充说明，重要操作应同时保留可见标签。',
    {
      "message · String": "必填，提示文字。",
      "child · Widget": "必填，触发区域。",
      "waitDuration · Duration": "鼠标停留多久后显示，默认 400 毫秒。",
    },
    TooltipDemo(),
  ),
  Entry(
    'login',
    '案例',
    '登录表单',
    'LoginDemo',
    LucideIcons.logIn,
    '单列布局适合小屏幕。填写任意示例值体验校验和等待状态，请勿输入真实密码。',
    {
      "布局": "表单宽度上限 360，垂直间距 12 至 32。",
      "表单": "TrInput 与 TrPasswordField 共享提交逻辑。",
      "异步": "提交期间禁用控件，失败保留输入，等待结束后检查 mounted。",
    },
    LoginDemo(),
  ),
  Entry(
    'settings',
    '案例',
    '偏好设置',
    'SettingsDemo',
    LucideIcons.settings2,
    '组合模式选择、开关和状态反馈。关闭通知时保留子项选择，以便重新开启。',
    {
      "依赖关系": "在上层保存模式和开关值，为静默模式传入 null 回调。",
      "状态反馈": "表单修改后隐藏已保存提示。",
      "数据范围": "示例状态只在本页有效。",
    },
    SettingsDemo(),
  ),
  Entry(
    'records',
    '案例',
    '数据列表',
    'RecordsDemo',
    LucideIcons.table2,
    '组合搜索、排序、分页和空状态。可以翻页、按数量排序，或搜索“图标”缩小范围。',
    {
      "数据来源": "使用静态记录，查询和排序只作用于副本。",
      "页码": "每页三行，修改查询或排序后回到第一页。",
      "无结果": "保留表头和搜索栏，点击清空按钮恢复列表。",
    },
    RecordsDemo(),
  ),
];
const guides = {
  '': '组件总览',
  'start': '快速开始',
  'design': '设计规范',
  'examples': '组合案例',
  'agent': 'AI Agent 指南',
};
final catalog = {for (final item in entries) item.id: item};
