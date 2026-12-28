import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class LongTextPagerDemo extends StatefulWidget {
  const LongTextPagerDemo({super.key});

  @override
  State<LongTextPagerDemo> createState() => _LongTextPagerDemoState();
}

class _LongTextPagerDemoState extends State<LongTextPagerDemo> {
  late final TextEditingController controller;
  late final TrLongTextPagerController pagerController;
  double fontSize = 16;
  double lineHeight = 1.55;
  double paragraphSpacing = 12;
  double readerHeight = 280;
  int currentPage = 1;

  static const _content =
      '分页阅读需要根据正文区域的实际高度排版，字号、行高和间距都会改变每页的容量。\n'
      'TrLongTextPager 会自动测量当前布局，并在页面尺寸或文字缩放变化时重新分页。\n'
      '当切点落在段落中间时，续页会延续原来的段落缩进状态，后面的段落照常缩进。\n'
      '分页页码可以接入外部控制器，默认页码栏只是一种参考实现。\n'
      '上下的描述行在组件外部布局，正文与页码会使用分配到的实际剩余空间。\n'
      '你可以编辑这段内容、缩放阅读区高度，并调整排版参数来观察页数变化。';

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: _content);
    pagerController = TrLongTextPagerController();
  }

  @override
  void dispose() {
    controller.dispose();
    pagerController.dispose();
    super.dispose();
  }

  void _resetPage() {
    pagerController.jumpToPage(1);
    setState(() => currentPage = 1);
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
        onChanged: (value) {
          pagerController.jumpToPage(1);
          setState(() {
            readerHeight = value;
            currentPage = 1;
          });
        },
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
        onChanged: (value) {
          pagerController.jumpToPage(1);
          setState(() {
            fontSize = value;
            currentPage = 1;
          });
        },
      ),
      TrSlider(
        value: lineHeight,
        min: 1,
        max: 2.2,
        divisions: 12,
        label: '${lineHeight.toStringAsFixed(2)} ×',
        onChanged: (value) {
          pagerController.jumpToPage(1);
          setState(() {
            lineHeight = value;
            currentPage = 1;
          });
        },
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
        onChanged: (value) {
          pagerController.jumpToPage(1);
          setState(() {
            paragraphSpacing = value;
            currentPage = 1;
          });
        },
      ),
      TrLongTextField(
        controller: controller,
        label: '输入分页正文',
        hint: '编辑文字后会根据阅读区域重新计算页数',
        onChanged: (_) => _resetPage(),
      ),
      TrCard(
        child: SizedBox(
          height: readerHeight,
          child: TrColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              TrText('上方描述行 · 阅读章节', style: context.ui.caption),
              Expanded(
                child: TrLongTextPager(
                  text: controller.text,
                  fontSize: fontSize,
                  lineHeight: lineHeight,
                  paragraphSpacing: paragraphSpacing,
                  controller: pagerController,
                  onPageChanged: (value) => setState(() => currentPage = value),
                  paginationBuilder: (context, page, pageCount, _) => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TrToolButton(
                        LucideIcons.chevronLeft,
                        '上一页',
                        page > 1 ? pagerController.previousPage : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TrText(
                          '$page / $pageCount',
                          key: const ValueKey('long-text-pager-count'),
                        ),
                      ),
                      TrToolButton(
                        LucideIcons.chevronRight,
                        '下一页',
                        page < pageCount ? pagerController.nextPage : null,
                      ),
                    ],
                  ),
                ),
              ),
              TrText('下方描述行 · 第 $currentPage 页', style: context.ui.caption),
            ],
          ),
        ),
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
