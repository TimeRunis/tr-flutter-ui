import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

import 'demos/accordion.dart';
import 'demos/adaptive.dart';
import 'demos/app_bar.dart';
import 'demos/autocomplete.dart';
import 'demos/avatar.dart';
import 'demos/back_to_top.dart';
import 'demos/badge.dart';
import 'demos/breadcrumbs.dart';
import 'demos/button.dart';
import 'demos/card.dart';
import 'demos/carousel.dart';
import 'demos/checkbox.dart';
import 'demos/column.dart';
import 'demos/color.dart';
import 'demos/date.dart';
import 'demos/date_range.dart';
import 'demos/dialog.dart';
import 'demos/divider.dart';
import 'demos/drawer.dart';
import 'demos/empty.dart';
import 'demos/filters.dart';
import 'demos/grid.dart';
import 'demos/icon.dart';
import 'demos/image.dart';
import 'demos/input.dart';
import 'demos/link.dart';
import 'demos/long_text.dart';
import 'demos/long_text_pager.dart';
import 'demos/long_text_field.dart';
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

const _columnPrinciple =
    '页面、表单或设置分组用 TrColumn 统一四周留白和相邻子项间距。需要行铺满可用宽度时设 crossAxisAlignment: CrossAxisAlignment.stretch。';
const _rowPrinciple =
    '单条信息、设置入口或可选项用 TrRow。把图标、主副标题和尾部控件放在对应位置，整行操作交给 onTap。弹出菜单和下拉选项用 TrMenuRow。';
const _insetPrinciple =
    '同一层留白只设置一次。TrCard 已有内边距时，内层 TrColumn 传 padding: EdgeInsets.zero。保留 TrRow 的行内边距，避免文字贴边。';
const containerPrinciples = {
  'TrColumn · 内容分组': _columnPrinciple,
  'TrRow · 信息行': _rowPrinciple,
  '嵌套与留白': _insetPrinciple,
  '纯排列 · Column / Row':
      '按钮并排、图标与文字组合或用 Expanded 分配剩余空间时，可直接用 Flutter 的 Row、Column。只需换行时用 Wrap。',
  '尺寸与约束': '给 TrRow 有限宽度。框架的 padding、margin 和 spacing 直接填基准值，由组件缩放一次。长列表优先用 TrListView 按需构建行。',
};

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
      "compact · bool": "默认 false，设为 true 时使用适合行内操作和对话框的紧凑高度。",
      "labelWidget · Widget?": "可选，替换按钮文字以加入图标、状态或自定义布局。",
    },
    ButtonDemo(),
  ),
  Entry(
    'text',
    '基础',
    '文字',
    'TrText',
    LucideIcons.type,
    '可选六级标题和常用正文样式，支持直接加粗。文字会根据所在区域的纯色背景选择对比色。',
    {
      "text · String": "必填，显示的文本。",
      "background · Color?":
          "文字所在背景色；省略时自动识别最近的 Material、ColoredBox、DecoratedBox 或 Ink 纯色背景。",
      "color · Color?": "自定义文字颜色，优先于自动对比色。",
      "variant · TrTextVariant?": "h1 至 h6 的基准字号依次为 32、26、22、20、17、15，默认字重 600。保留 body、label、caption、title 和 heading。省略时继承外层文字样式。",
      "bold · bool?": "true 使用 700，false 使用 400。省略时保留 style、预设或外层样式的字重。",
      "style · TextStyle?":
          "在框架文字角色或外层样式上自定义。字号、字距、字间距和显式行高仍响应全局自适应比例。style.color 优先于自动对比色。",
      "textAlign / maxLines / overflow": "与 Text 同名参数一致。",
      "semanticsLabel · String?": "可选的语义标签。",
      "autoContrast · bool": "默认 true，自动选择对比色；设为 false 时继承外层文字颜色。",
      "firstLineIndentEm / firstLineIndentText":
          "可选的 em 首行缩进和缩进字符，缩进字符显示在预留宽度内。",
    },
    TextDemo(),
  ),
  Entry(
    'long_text',
    '基础',
    '长文本',
    'TrLongText',
    LucideIcons.alignLeft,
    '用于说明和阅读型内容。支持局部字号、行高、段落间距和按 em 设置的首行缩进。',
    {
      'text · String': '必填，按换行拆分段落，空行会被忽略。',
      'indentParagraphs · bool':
          '默认 true，先去掉段首已有空白，再按 indentEm 留出首行宽度；设为 false 时保留传入的原始缩进。',
      'indentEm · double': '首行缩进宽度，单位为 em，默认 2，会随自适应字号和系统文字缩放变化。',
      'indentText · String': '可选缩进字符，默认空字符串。字符显示在预留宽度起点，不决定缩进宽度，超出预留宽度时会裁剪。',
      'fontSize · double?': '可选，指定自适应前的字号；省略时继承外层文字字号。',
      'lineHeight · double?':
          '可选行高倍数，例如 1.7 表示行高约为最终字号的 1.7 倍；省略时沿用 style.height 或继承行高。',
      'paragraphSpacing · double': '段落间距基准值，默认 12，并随 TrAdaptiveScope 自适应。',
      'style / color / background / autoContrast': '沿用 TrText 的文字样式和对比度设置。',
      'textAlign · TextAlign?': '可选，设置所有段落的对齐方式。',
    },
    LongTextDemo(),
  ),
  Entry(
    'long_text_pager',
    '基础',
    '分页长文本',
    'TrLongTextPager',
    LucideIcons.bookOpenText,
    '调整页内留白，观察每行字数和总页数的变化。滑动正文或点击分页栏都能翻页。',
    {
      'text · String': '必填的完整正文。每个非空行作为一个段落。',
      'fontSize / lineHeight': '自适应前的字号和行高倍数，测量与显示使用相同设置。',
      'paragraphSpacing · double': '段落间距，默认 12。',
      'indentParagraphs / indentEm / indentText': '控制段落首行缩进、宽度和可选缩进字符。',
      'controller · TrLongTextPagerController': '必传，由调用方创建和释放。通过 initialPage 指定初始页码，默认 1。用 jumpToPage、nextPage 和 previousPage 翻页。',
      'controller.page / pageCount': '当前页码从 1 开始。布局完成前、空正文或空间不足时，pageCount 为 0，isReady 为 false。可用 hasPreviousPage 和 hasNextPage 判断能否翻页。',
      'controller.pages / currentPage': '只读分页列表和当前页信息。每个 TrLongTextPage 包含原文范围 [start, end) 和是否跨页续段的 continuesParagraph。无可读页时 currentPage 为 null。',
      'pagerBuilder · TrLongTextPagerBuilder?': '接收上下文、当前页码、总页数、控制器和 pageBuilder。首次布局使用临时页数，应直接构建正文以获得实际页数。省略时仅显示当前页。',
      'pageBuilder · TrLongTextPageBuilder': '在 PageView.builder 中用 pageBuilder(context, index + 1) 构建正文。可以在它外面包 Padding 或 SafeArea，组件会按剩余宽高重新分页。',
      'onPageChanged · ValueChanged<int>?': '翻页或重排导致页码变动时触发。仅分页范围变化时可监听控制器。',
      'style / color / background / autoContrast / textAlign':
          '控制正文文字样式、显式颜色、自动对比背景和对齐方式。',
      'layout': '每页正文应使用相同的有限宽高和排版设置。有页眉和页脚时，用 Expanded 把剩余高度分配给正文。',
    },
    LongTextPagerDemo(),
  ),
  Entry(
    'long_text_field',
    '表单',
    '长文本输入框',
    'TrLongTextField',
    LucideIcons.notebookPen,
    '适合输入说明、备注等多行内容，默认显示五行并支持内部滚动。',
    {
      'controller / initialValue': '可选，二者互斥；传入 controller 时由调用方释放。',
      'minLines / maxLines':
          '默认显示 5 行，最多扩展到 8 行；超出后在输入框内部滚动。maxLines 可设为 null。',
      'hint / label / error': '可选的提示、标签和错误文本，也可使用对应 Widget 参数自定义。',
      'onChanged / onSubmitted / validator': '输入变化、提交和表单校验回调。',
      'enabled / focusNode': '可用状态和可选焦点控制。',
      'keyboardType / textInputAction': '默认多行键盘和换行操作。',
    },
    LongTextFieldDemo(),
  ),
  Entry(
    'icon',
    '基础',
    '图标',
    'TrIcon',
    LucideIcons.shapes,
    '默认尺寸统一为 18 逻辑像素，随屏幕宽度自适应。颜色继承外层 IconTheme，也可指定固定尺寸。',
    {
      "icon · IconData?": "必填，通常使用 LucideIcons 中的图标。",
      "size · double? / TrIconSize": "可传 TrIconSize.h1 至 h6，依次为 32、28、24、20、18、16。默认 h5，也可传自定义数值或用 null 继承 IconTheme 的尺寸。",
      "adaptiveSize · bool": "默认 true。设为 false 时 size 使用固定逻辑像素，不受自适应比例影响。",
      "color · Color?": "可选，省略时继承外层图标颜色。",
      "semanticLabel · String?": "可选，为图标提供无障碍说明。",
      "fill / weight / grade / opticalSize": "可选，控制支持可变字形轴的图标。",
    },
    IconDemo(),
  ),
  Entry(
    'image',
    '基础',
    '图片',
    'TrImage',
    LucideIcons.image,
    '统一圆角、加载占位和错误显示，支持资源、网络和内存图片。',
    {
      "image · ImageProvider<Object>": "必填，也可使用 asset、network 或 memory 命名构造函数。",
      "width / height · double?": "可选，推荐传入尺寸或放在有界布局中避免加载期间跳动。",
      "fit · BoxFit?": "默认 cover。",
      "borderRadius · BorderRadiusGeometry": "默认四角圆角 12px。",
      "placeholder · Widget?": "可选，加载时替换默认进度占位。",
      "errorBuilder · ImageErrorWidgetBuilder?": "可选，替换默认错误图标。",
      "semanticLabel · String?": "可选，为有内容的图片提供无障碍说明。",
    },
    ImageDemo(),
  ),
  Entry(
    'column',
    '布局',
    '纵向容器',
    'TrColumn',
    LucideIcons.panelTop,
    '纵向通用内容容器，默认提供 16px 自适应内边距，并在相邻子项间留 12px。纯排列请直接使用 Flutter Column。',
    {
      "使用原则": _columnPrinciple,
      "嵌套与留白": _insetPrinciple,
      "children · List<Widget>": "必填，按顺序垂直排列子项。",
      "padding · EdgeInsetsGeometry":
          "默认四周 16px，作为内容内边距并随间距比例自适应。传 EdgeInsets.zero 可移除。",
      "margin · EdgeInsetsGeometry": "默认 0px，控制容器与外部内容的间隔并随间距比例自适应。",
      "spacing · double": "默认子项间距 12px，设为 0 可贴合子项。",
      "mainAxisAlignment / mainAxisSize": "控制垂直方向的分布和尺寸。",
      "crossAxisAlignment": "控制水平方向的对齐。",
      "textDirection / verticalDirection / textBaseline": "与 Column 同名参数一致。",
    },
    ColumnDemo(),
  ),
  Entry(
    'adaptive',
    '布局',
    '自适应尺寸',
    'TrAdaptiveScope',
    LucideIcons.scan,
    '拖动模拟视图宽度，查看组件、图标、间距和文字变化。可以集中覆盖各比例或关闭作用域自适应。',
    {
      '默认比例': '组件在 360–420px 逻辑宽度间从 0.82 过渡到 1，420–1280px 保持 1，1280–1920px 再增至 1.12。两端封顶。',
      '间距比例': '在窄屏适度收紧，并在宽屏稍微增加。',
      '文字比例': '字号与字距响应文字比例，显式行高由 lineHeightScale 单独调整，并继续遵守系统无障碍文字缩放。',
      'enabled · bool': '默认 true。设为 false 会在当前子树关闭全部框架自适应比例。',
      'componentScale / iconScale / spacingScale / textScale / lineHeightScale / letterSpacingScale · double?':
          '可选固定倍率。省略时按默认比例计算，设为 1 可保持基准值。iconScale 省略时跟随 componentScale。',
      'TrAdaptiveScale API': '自定义 Widget 可用 componentSize、iconSize、space、fontSize、lineHeightValue 获取适配数值。',
      '固定尺寸':
          'TrIcon 可设 adaptiveSize: false 使用固定逻辑像素。TrColumn 和框架组件的自定义数值默认仍会自适应。',
      'TrAdaptiveScope': '可放在 MaterialApp.builder 中统一覆盖整个应用，也可放在局部子树。',
    },
    AdaptiveDemo(),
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
      "hintWidget / labelWidget / errorWidget · Widget?":
          "可选，分别自定义占位内容、浮动标签和错误提示。",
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
      "labelWidget / subtitleWidget · Widget?": "可选，分别替换标题和说明文本。",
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
    '单个背景轨道内的滑块式分段选择。默认按父级可用宽度展开；等宽切换少量同级内容，选中状态由父组件维护。',
    {
      "labels · List<String>": "位置参数，传入简短标签。",
      "labelWidgets · List<Widget>?": "可选，按相同顺序替换标签内容，长度需要与 labels 相同。",
      "labelBuilder · Widget Function(int, String, bool)?":
          "可选，按下标、默认文本和选中状态动态构建标签内容，优先级高于 labelWidgets。",
      "tabPaddingBuilder · EdgeInsetsGeometry Function(...) ?":
          "可选，按下标、文本、选中状态和单个标签可用宽度返回各自内边距。默认四周 2px。",
      "padding · EdgeInsetsGeometry": "可选，轨道和标签之间的内部留白，默认四周 5px，并随自适应间距缩放。",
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
      "labelWidget · Widget?": "可选，替换标签文字以自定义布局。",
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
      "labelWidget · Widget?": "可选，替换标签文字。",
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
      "labelWidget · Widget?": "可选，替换任务名文本以组合图标或状态。",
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
      "hintWidget · Widget?": "可选，替换未选择时的占位文字。",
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
      "errorWidget · Widget?": "可选，替换错误文字并保留重试操作。",
      "empty / endLabel": "空态与全部加载完的提示，endLabel 传 null 可隐藏。",
      "endLabelWidget · Widget?": "可选，替换全部加载完的提示。",
      "padding / controller / physics / loadMoreThreshold":
          "滚动与布局的可选配置；阈值默认 240。",
      "animation · TrMasonryAnimation":
          "fade（默认，列数变化时淡入）、reflow（子项从旧位置滑到新位置）或 none。",
      "lazy · bool": "默认 true，仅为视口和缓存范围请求条目。设为 false 会预先创建全部条目的 Widget 配置。",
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
      "columns · List<TrTableColumn<T>>":
          "必填，每列传入标题和单元格构建方法。sortable 启用排序，numeric 让数字靠右。",
      "TrTableColumn.labelWidget · Widget?": "可选，替换默认列标题。",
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
      "underline · bool": "默认 true，可关闭下划线，用于面包屑等导航。",
      "foregroundColor · Color?": "可选，覆盖默认强调色。",
      "labelWidget · Widget?": "可选，替换默认链接文字。",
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
      "foregroundColor · Color?": "可选，覆盖默认强调色。",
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
      "labelWidget · Widget?": "可选，替换中间的默认文字标签。",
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
      "使用原则": _rowPrinciple,
      "布局约束":
          "父级需提供有限宽度。仅并排放置多个控件时用 Flutter Row，行与行的间距由外层 TrColumn.spacing 控制。",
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
    '放在 Scaffold.appBar 中，提供页面标题、返回入口和常用操作。需要随当前自适应作用域调整高度时使用 TrAppBar.adaptive(context, ...)。',
    {
      "TrAppBar.adaptive(context, ...)": "读取当前 TrAdaptiveScope 并同步调整 preferredSize 与工具栏高度。Flutter 的 PreferredSizeWidget 本身不接收 BuildContext。",
      "title · String": "必填，过长时自动省略。",
      "titleWidget · Widget?": "可选，替换默认文本标题，以加入图标、状态或其他自定义内容。",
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
      "TrDestination.labelWidget · Widget?": "可选，替换导航项标签。",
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
      "labelWidgets · List<Widget>?": "可选，按相同顺序替换路径标签，长度需要与 labels 相同。",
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
      "labelWidgets · List<Widget>?": "可选，按相同顺序替换步骤名称，长度需要与 labels 相同。",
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
      "title · String": "必填，默认操作名称。",
      "titleWidget · Widget?": "可选，替换默认名称以显示图标、状态或自定义布局。",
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
      "itemBuilder · Widget Function(T, String)?": "可选，为每个菜单项构建自定义内容。",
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
    '点击或拖动底栏切换内容，移动时可观察液态玻璃对图标和文字的折射。导航条填充父级宽度，组件需要有界高度。',
    {
      "tabs · List<TrFilterTab>": "位置参数，包含标题、图标和可选的 badge。",
      "TrFilterTab.labelWidget · Widget?": "可选，替换对应导航标签。",
      "index / select": "选中下标和落定后的回调。",
      "pageBuilder · IndexedWidgetBuilder": "必填，按下标构建页面。",
      "glass · bool": "必填，开启玻璃效果。减少动画时停用折射动画。",
      "glassStyle · TrLiquidGlassStyle":
          "可选，配置玻璃底栏和移动镜片。用 copyWith 更新部分参数，保留当前页。",
      "refractiveIndex · 折射率": "模拟折射率，默认 1.5，最小 1。设为 1 关闭折射和色散，保留毛玻璃与镜片形变。",
      "centerZoom · 中心放大": "中心采样偏移比例，范围 0–1，默认 0.105。数值越大，镜片中央的图标与文字越大。",
      "edgeWidth · 边缘宽度": "边缘折射带宽度，默认 22 个逻辑像素。设为 0 关闭边缘偏移和色散。",
      "edgeDisplacement · 边缘偏移": "边缘采样偏移量，默认 12 个逻辑像素。与色散均以折射率 1.5 为基准。",
      "dispersion · 色散": "红蓝通道各自的偏移量，默认 3.2 个逻辑像素。设为 0 去掉彩边。",
      "blurSigma · 背景模糊": "底栏高斯模糊的标准差，默认 20。设为 0 跳过背景模糊。",
      "tintOpacity · 底色不透明度": "主题渐变的不透明度倍率，范围 0–1，默认 1。调低后更容易看见底栏下方的内容。",
      "lensExpansion · 镜片形变倍率": "默认 1，控制切换时的放大和拉伸。设为 0 保持原尺寸，不改变标签点击范围。",
      "margin · EdgeInsetsGeometry?":
          "可选，覆盖导航条外边距。默认水平 12、上 4、下 14，并随 TrAdaptiveScope 间距缩放。",
      "padding · EdgeInsetsGeometry": "可选，玻璃表面和标签内容之间的内部留白，默认四周 7px，并随自适应间距缩放。",
      "tabPaddingBuilder · EdgeInsetsGeometry Function(...) ?":
          "可选，按下标、文本、选中状态和单个标签可用宽度返回各自内边距。默认水平 4px、垂直 2px，标签之间另有 8px 间距。",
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
      "titleWidget · Widget?": "可选，替换标题文本以加入自定义内容。",
      "child · Widget": "必填，窗口内容，需要放在有界高度内。",
      "leading / actions": "可选，标题图标与附加操作。",
      "isMaximized · bool": "由宿主同步。最大化时边框和内容裁剪均为直角，还原后恢复圆角设置。",
      "borderRadius · BorderRadiusGeometry":
          "普通窗口默认半径为 8 个逻辑像素。按宿主调整，方角窗口传 BorderRadius.zero。",
      "adaptiveBorderRadius · bool":
          "默认 false，圆角固定。开启后普通窗口半径跟随组件比例缩放，标题栏高度独立自适应。",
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
      "labelWidget · Widget?":
          "TrMenuBarMenu 和 TrMenuBarAction 均可传入自定义 Widget，替换默认文本。",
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
    'TrListView 提供可切换懒加载的通用列表。TrFastScrollView 接收 Sliver，可用 SliverList.builder 按视口构建长列表。滚动时显示滚动条，停止操作 1 秒后淡出。',
    {
      "slivers · List<Widget>": "必填，传入 SliverList 等 sliver。",
      "controller · ScrollController?": "可选，与 TrBackToTop 等滚动组件共用；不传时由组件内部创建。",
      "TrListView.itemCount / itemBuilder": "必填，条目数和条目构建器。",
      "TrListView.lazy · bool":
          "默认 true，仅构建视口与缓存范围内的条目。设为 false 会预先创建全部条目的 Widget 配置。",
      "TrListView.itemExtent / padding / physics / empty":
          "可选固定行高、内边距、滚动物理效果和空状态。",
    },
    ScrollDemo(),
  ),
  Entry(
    'back_to_top',
    '导航',
    '回到顶部',
    'TrBackToTop',
    LucideIcons.arrowUpToLine,
    '滚动超过阈值后显示悬浮按钮，点击平滑返回列表顶部。示例与 TrFastScrollView 共用滚动控制器。',
    {
      "controller · ScrollController": "必填，同时传给 child 内的纵向滚动组件。",
      "child · Widget": "必填，通常是 ListView 或 CustomScrollView。",
      "threshold · double": "显示按钮的滚动距离，默认 320px。",
      "duration / curve": "返回顶部动画时长默认跟随 TrMotionScope，曲线默认 easeOutCubic。",
      "alignment / padding": "悬浮位置默认右下角，距边缘 16px。",
      "tooltip / icon": "默认按钮的无障碍名称和图标。",
      "buttonBuilder · Widget Function(BuildContext, VoidCallback)?":
          "可选，构建自定义悬浮操作按钮。",
    },
    BackToTopDemo(),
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
      "hintWidget · Widget?": "可选，替换未选择时的提示。",
      "optionBuilder · Widget Function(T, String)?": "可选，为菜单项和已选值构建自定义内容。",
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
    '点击标签添加或移除选项，文字和勾选标记随当前底色更新。此示例最多选择两项。',
    {
      "options · Map<T, String>": "必填，使用稳定的键和显示标签。",
      "value · Set<T>": "必填，当前选中键的集合。",
      "onChanged · ValueChanged<Set<T>>?": "必填，返回新集合，传 null 禁用。",
      "maxSelected · int?": "达到上限后禁用其余选项。默认不限。",
      "labelBuilder · Widget Function(T, String)?":
          "可选，自定义标签使用 TrText(label, autoContrast: false) 可继承选中状态对应的文字颜色。",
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
      "labelBuilder · Widget Function(T, String)?": "可选，为每个选项构建自定义内容。",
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
      "hintWidget · Widget?": "可选，替换搜索占位文字。",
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
      "fieldViewBuilder / optionsViewBuilder": "可选 Widget 构建器，替换默认输入框或候选列表。",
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
      "hintWidget · Widget?": "可选，替换密码框占位提示。",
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
      "hintWidget · Widget?": "可选，替换未选择时的提示。",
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
      "hintWidget · Widget?": "可选，替换未选择时的提示。",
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
    {
      "count · int": "必填，小于等于 0 时隐藏徽标。",
      "child · Widget?": "可选，徽标包裹的内容。省略时单独显示数字。",
      "badgeWidget · Widget?": "可选，替换数字显示。",
      "offset · Offset": "徽标相对右上角的位置偏移。",
      "maxCount / backgroundColor": "数量上限默认 99，可覆盖徽标背景色。",
      "foregroundColor · Color?": "可选，覆盖徽标文字色，默认按底色自动选择对比色。",
    },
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
      "title · String": "必填，默认标题文本。",
      "titleWidget · Widget?": "可选，替换默认标题，可组合文字、图标、状态标签等内容。组件会合并标准标题文字样式。",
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
      "TrTreeNode.labelWidget · Widget?": "可选，替换节点文本以自定义布局和状态展示。",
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
      "title · String / titleWidget · Widget?": "传入自定义标题 Widget 时替换默认文本。",
      "icon / hint / hintWidget / action": "可替换收件箱图标，补充文字或自定义说明 Widget 和操作。",
      "TrErrorLine(text, retry: …)": "展示错误，可选重试回调。",
      "TrErrorLine.textWidget · Widget?": "可选，替换错误文字内容。",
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
      "messageWidget · Widget?": "可选，替换消息文本以使用富文本或自定义布局。",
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
      "TrPanelDialog(title, body, titleWidget: …)":
          "必填标题和内容，可选自定义标题 Widget，面板最大宽度 420。",
      "showTrPanel<T>": "传入 context 和 builder，await 返回 T?。",
      "TrPanelAnchor.builder": "用 builder 的上下文作为触发位置。",
      "showTrConfirm(context, title, detail, action)": "危险操作确认，可传 titleWidget、detailWidget 和 actionWidget 自定义内容。取消或点遮罩返回 false。",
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
      "context / title / builder":
          "必填，页面上下文、标题和内容构建方法。可传 titleWidget 自定义标题，内容区域自动滚动。",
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
      "context / title / builder": "必填，页面上下文、标题和滚动内容构建方法。可传 titleWidget 自定义标题。",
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
    '提示按内容确定宽高，长文字自动换行。不同位置可同时显示，同一位置的新消息替换旧消息并重新计时。',
    {
      "context · BuildContext": "必填，使用最近的 Overlay，通常传入页面上下文。",
      "message · String": "必填，默认使用 TrText 显示。",
      "duration · Duration": "停留时间，默认 3 秒，不含淡入和淡出动画。",
      "alignment · AlignmentGeometry": "默认 Alignment.bottomCenter。支持九个常用位置和 AlignmentDirectional，自动避开安全区和键盘。",
      "padding · EdgeInsetsGeometry": "内容内边距默认左右 12、上下 10，跟随框架间距比例。",
      "margin · EdgeInsetsGeometry": "距离可用区域边缘默认 16，跟随框架间距比例。",
      "messageWidget · Widget?": "可选，替换轻提示文字内容。",
      "action · SnackBarAction?": "点击后关闭当前提示并触发回调，可在回调内显示新提示。",
      "hideTrToast(context, alignment: …)":
          "关闭指定位置的提示。省略 alignment 关闭当前浮层内的所有轻提示。",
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
      "richMessage · InlineSpan?": "可选，使用富文本替换普通提示文字。",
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
  'api': '全局 API',
  'design': '设计规范',
  'examples': '组合案例',
  'agent': 'AI Agent 指南',
};
final catalog = {for (final item in entries) item.id: item};
