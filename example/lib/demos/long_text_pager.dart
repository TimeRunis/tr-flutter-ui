import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class LongTextPagerDemo extends StatefulWidget {
  const LongTextPagerDemo({super.key});

  @override
  State<LongTextPagerDemo> createState() => _LongTextPagerDemoState();
}

class _LongTextPagerDemoState extends State<LongTextPagerDemo> {
  final pagerController = TrLongTextPagerController();
  final pageViewController = PageController(keepPage: false);
  String text = _content;
  double fontSize = 16;
  double lineHeight = 1.55;
  double paragraphSpacing = 12;
  double readerHeight = 280;
  double pagePadding = 12;

  static const _content =
      '分页阅读需要根据正文区域的实际高度排版，字号、行高和间距都会改变每页的容量。\n'
      'TrLongTextPager 会自动测量当前布局，并在页面尺寸或文字缩放变化时重新分页。\n'
      '当切点落在段落中间时，续页会延续原来的段落缩进状态，后面的段落照常缩进。\n'
      '试试向左滑动正文，或点击下方的下一页。两种操作会更新同一个页码。\n'
      '上下的描述行在组件外部布局，正文会使用分配到的实际剩余空间。\n'
      '拖动正文内边距滑块，观察每行文字和每页容量如何随留白变化。\n'
      '也可以粘贴自己的正文，看看换行和段落缩进是否符合预期。\n'
      '内容和排版设置由示例页面管理。每次修改后，阅读位置都会回到第一页。';

  @override
  void initState() {
    super.initState();
    pagerController.addListener(_syncPageView);
  }

  @override
  void dispose() {
    pagerController.removeListener(_syncPageView);
    pagerController.dispose();
    pageViewController.dispose();
    super.dispose();
  }

  void _updateLayout(VoidCallback update) {
    pagerController.jumpToPage(1);
    setState(update);
  }

  void _syncPageView() {
    if (!pageViewController.hasClients || !pagerController.isReady) return;
    final target = pagerController.page - 1;
    // 滑动跨过半页时也会更新页码，避免跳转打断当前手势。
    if (pageViewController.page?.round() != target) {
      pageViewController.jumpToPage(target);
    }
  }

  @override
  Widget build(BuildContext context) => TrColumn(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      TrRow(
        title: const TrText('阅读区高度'),
        trailing: _value(context, '${readerHeight.round()} px'),
        padding: EdgeInsets.zero,
        minHeight: 0,
      ),
      TrSlider(
        value: readerHeight,
        min: 180,
        max: 420,
        divisions: 12,
        onChanged: (value) => _updateLayout(() => readerHeight = value),
      ),
      TrRow(
        title: const TrText('正文内边距'),
        trailing: _value(
          context,
          '${context.trAdaptive.space(pagePadding).toStringAsFixed(1)} px',
        ),
        padding: EdgeInsets.zero,
        minHeight: 0,
      ),
      TrSlider(
        value: pagePadding,
        min: 0,
        max: 32,
        divisions: 16,
        onChanged: (value) => _updateLayout(() => pagePadding = value),
      ),
      TrRow(
        title: const TrText('字体与行高'),
        trailing: _value(
          context,
          '${fontSize.round()} px · ${lineHeight.toStringAsFixed(2)} ×',
        ),
        padding: EdgeInsets.zero,
        minHeight: 0,
      ),
      TrSlider(
        value: fontSize,
        min: 12,
        max: 24,
        divisions: 12,
        onChanged: (value) => _updateLayout(() => fontSize = value),
      ),
      TrSlider(
        value: lineHeight,
        min: 1,
        max: 2.2,
        divisions: 12,
        label: '${lineHeight.toStringAsFixed(2)} ×',
        onChanged: (value) => _updateLayout(() => lineHeight = value),
      ),
      TrRow(
        title: const TrText('段落间距'),
        trailing: _value(context, '${paragraphSpacing.round()} px'),
        padding: EdgeInsets.zero,
        minHeight: 0,
      ),
      TrSlider(
        value: paragraphSpacing,
        min: 0,
        max: 24,
        divisions: 12,
        onChanged: (value) => _updateLayout(() => paragraphSpacing = value),
      ),
      TrLongTextField(
        initialValue: _content,
        label: '输入分页正文',
        hint: '编辑文字后会根据阅读区域重新计算页数',
        onChanged: (value) => _updateLayout(() => text = value),
      ),
      TrCard(
        child: SizedBox(
          height: readerHeight,
          child: TrColumn(
            padding: EdgeInsets.zero,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              TrText('上方描述行 · 阅读章节', style: context.ui.caption),
              Expanded(
                child: TrLongTextPager(
                  text: text,
                  fontSize: fontSize,
                  lineHeight: lineHeight,
                  paragraphSpacing: paragraphSpacing,
                  controller: pagerController,
                  pagerBuilder:
                      (context, page, pageCount, pager, pageBuilder) =>
                          PageView.builder(
                            controller: pageViewController,
                            itemCount: pageCount,
                            onPageChanged: (index) =>
                                pager.jumpToPage(index + 1),
                            itemBuilder: (context, index) => Padding(
                              padding: EdgeInsets.all(
                                context.trAdaptive.space(pagePadding),
                              ),
                              child: pageBuilder(context, index + 1),
                            ),
                          ),
                ),
              ),
              ListenableBuilder(
                listenable: pagerController,
                builder: (context, _) => TrText(
                  pagerController.isReady
                      ? '下方描述行 · 第 ${pagerController.page} 页'
                      : '下方描述行',
                  style: context.ui.caption,
                ),
              ),
            ],
          ),
        ),
      ),
      ListenableBuilder(
        listenable: pagerController,
        builder: (context, _) => pagerController.isReady
            ? TrPagination(
                page: pagerController.page,
                pageCount: pagerController.pageCount,
                onChanged: pagerController.jumpToPage,
              )
            : const SizedBox.shrink(),
      ),
    ],
  );

  Widget _value(BuildContext context, String value) => SizedBox(
    width: context.trAdaptive.space(124),
    child: Align(
      alignment: Alignment.centerRight,
      child: TrText(value, textAlign: TextAlign.end),
    ),
  );
}
