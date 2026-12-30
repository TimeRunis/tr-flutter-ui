import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

import 'catalog.dart';
import 'demos/row.dart';

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, this.description, {super.key, this.subtitle});
  final String title, description;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 14,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            header: true,
            child: TrText(
              title,
              variant: TrTextVariant.heading,
              autoContrast: false,
            ),
          ),
          if (subtitle != null)
            TrText(
              subtitle!,
              variant: TrTextVariant.title,
              style: TextStyle(color: context.ui.muted),
              autoContrast: false,
            ),
        ],
      ),
      SizedBox(height: context.trAdaptive.space(10)),
      TrText(
        description,
        variant: TrTextVariant.body,
        style: TextStyle(color: context.ui.muted, height: 1.65),
        autoContrast: false,
      ),
    ],
  );
}

class Gallery extends StatelessWidget {
  const Gallery({
    super.key,
    required this.group,
    required this.onFilter,
    required this.go,
  });
  final String group;
  final ValueChanged<String> onFilter, go;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final cases = group == '案例';
    final all = entries.where((e) => e.group != '案例');
    final items = (group == '全部' ? all : entries.where((e) => e.group == group))
        .toList(growable: false);
    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth >= 790
            ? 3
            : box.maxWidth >= 510
            ? 2
            : 1;
        return SizedBox(
          width: double.infinity,
          child: CustomScrollView(
            key: PageStorageKey('gallery-$group'),
            primary: false,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      cases
                          ? const PageHeading(
                              '组合案例',
                              '通过登录、偏好设置和数据列表，查看多个组件如何协作。案例仅使用本地数据。',
                            )
                          : PageHeading(
                              '组件总览',
                              '${all.length} 组通用 Flutter 组件。选择组件，查看交互示例、源码与参数。',
                            ),
                      if (!cases) ...[
                        const SizedBox(height: 22),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final g in [
                              '全部',
                              ...groups.where((g) => g != '案例'),
                            ])
                              Semantics(
                                selected: group == g,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    backgroundColor: g == group
                                        ? ui.ink
                                        : ui.panel,
                                    foregroundColor: g == group
                                        ? ui.canvas
                                        : ui.muted,
                                    minimumSize: const Size(60, 34),
                                    visualDensity: VisualDensity.standard,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                    ),
                                    shape: const StadiumBorder(),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () => onFilter(g),
                                  child: TrText(
                                    g,
                                    variant: TrTextVariant.label,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                    autoContrast: false,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisExtent: cases ? 258 : 190,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 26,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _Tile(item, () => go(item.id), key: ValueKey(item.id));
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 64)),
            ],
          ),
        );
      },
    );
  }
}

class _Tile extends StatefulWidget {
  const _Tile(this.item, this.open, {super.key});
  final Entry item;
  final VoidCallback open;
  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final item = widget.item;
    final cases = item.group == '案例';
    return Semantics(
      button: true,
      label: '${item.title} ${item.api}',
      onTap: widget.open,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        hoverColor: Colors.transparent,
        onTap: widget.open,
        onHover: (v) => setState(() => hover = v),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedContainer(
              duration: context.feedbackTime,
              height: cases ? 220 : 154,
              decoration: BoxDecoration(
                color: Color.lerp(ui.canvas, ui.panel, .57),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: hover ? ui.muted : ui.line),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: IgnorePointer(
                  child: ExcludeFocus(
                    child: KeyedSubtree(
                      key: ValueKey('gallery-preview-${item.id}-${ui.dark}'),
                      child: TickerMode(
                        enabled: false,
                        child: Theme(
                          // Gallery previews use one complete palette. The tile
                          // key remounts this paused subtree when brightness flips.
                          data: ui.theme,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: SizedBox(
                                  width: cases ? 292 : 232,
                                  child: Material(
                                    type: MaterialType.transparency,
                                    child: DefaultTextStyle.merge(
                                      style: TextStyle(color: ui.ink),
                                      child: MediaQuery.withNoTextScaling(
                                        child: _Sample(item),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Row(
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      item.api,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: ui.muted),
                    ),
                  ),
                  if (hover)
                    Icon(LucideIcons.arrowUpRight, size: 16, color: ui.muted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact compositions for the index. Live examples are mounted on detail pages.
class _Sample extends StatelessWidget {
  const _Sample(this.item);
  final Entry item;
  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    Widget row(List<Widget> children) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 10,
      children: children,
    );
    Widget column(List<Widget> children) =>
        Column(mainAxisSize: MainAxisSize.min, spacing: 10, children: children);
    return switch (item.id) {
      'text' => column(const [
        TrText('一级标题', variant: TrTextVariant.h1),
        TrText('三级标题', variant: TrTextVariant.h3),
        TrText('加粗正文', variant: TrTextVariant.body, bold: true),
      ]),
      'icon' => row(const [
        TrIcon(LucideIcons.house, size: TrIconSize.h1),
        TrIcon(LucideIcons.folder, size: TrIconSize.h2),
        TrIcon(LucideIcons.image, size: TrIconSize.h3),
        TrIcon(LucideIcons.settings, size: TrIconSize.h4),
        TrIcon(LucideIcons.star, size: TrIconSize.h5),
        TrIcon(LucideIcons.bell, size: TrIconSize.h6),
      ]),
      'button' => row([
        TrButton('新建', icon: LucideIcons.plus, onPressed: () {}),
        TrButton('取消', style: TrButtonStyle.secondary, onPressed: () {}),
      ]),
      'input' => const TrInput(hint: '请输入名称', icon: LucideIcons.userRound),
      'avatar' => row(const [
        TrAvatar('林夏', size: 46),
        TrAvatar('Alex', size: 46),
        Stack(
          children: [
            TrAvatar('周', size: 46),
            Positioned(bottom: 0, right: 0, child: TrPresenceDot(true)),
          ],
        ),
        TrAvatar('团队', size: 46, icon: LucideIcons.users),
      ]),
      'switch' => column([
        TrSwitch('接收通知', value: true, onChanged: (_) {}),
        TrSwitch('显示预览', value: false, onChanged: (_) {}),
      ]),
      'tabs' => TrTabs(const ['全部', '待办', '完成'], 1, (_) {}),
      'tag' => row(const [
        TrTag('已完成', tone: TrTone.success, icon: LucideIcons.check),
        TrTag('进行中', tone: TrTone.info),
        TrTag('草稿'),
      ]),
      'progress' => const TrProgress(value: .68, label: '导入数据'),
      'checkbox' => column([
        TrCheckbox('图片', value: true, onChanged: (_) {}),
        TrCheckbox('文件', value: false, onChanged: (_) {}),
      ]),
      'row' => const RowDemo(),
      'radio' => TrRadioGroup(
        options: const {0: '所有人可见', 1: '团队可见'},
        value: 0,
        onChanged: (_) {},
      ),
      'slider' => TrSlider(value: .4, onChanged: (_) {}),
      'badge' => row(const [Icon(LucideIcons.inbox), TrBadge(8), TrBadge(128)]),
      'scroll' => column([
        for (int i = 1; i <= 3; i++)
          Row(
            children: [
              Text('0$i', style: ui.caption),
              const SizedBox(width: 12),
              Expanded(child: Container(height: 8, color: ui.line)),
            ],
          ),
      ]),
      'filters' => SizedBox(
        height: 100,
        child: TrFloatingFilters(
          const [
            TrFilterTab('全部', LucideIcons.inbox),
            TrFilterTab('待办', LucideIcons.clock, badge: 3),
            TrFilterTab('完成', LucideIcons.check),
          ],
          0,
          (_) {},
          glass: false,
          pageBuilder: (_, _) => const SizedBox.shrink(),
        ),
      ),
      'notice' => const TrNotice('已保存所有更改', tone: TrTone.success),
      'toast' => Center(
        child: Material(
          color: ui.ink,
          borderRadius: BorderRadius.circular(
            context.trAdaptive.componentSize(14),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.trAdaptive.space(12),
              vertical: context.trAdaptive.space(10),
            ),
            child: const TrText('已归档'),
          ),
        ),
      ),
      'empty' => const TrEmptyView('暂无数据', icon: LucideIcons.inbox),
      'dialog' => TrCard(
        child: column([
          Text('删除草稿？', style: ui.title),
          row([
            TrButton('取消', style: TrButtonStyle.ghost, onPressed: () {}),
            TrButton('删除', style: TrButtonStyle.danger, onPressed: () {}),
          ]),
        ]),
      ),
      'login' => column([
        const Icon(LucideIcons.lockKeyhole, size: 36),
        Text('欢迎回来', style: ui.title),
        const TrInput(hint: '账号', icon: LucideIcons.userRound),
        TrButton('登录', onPressed: () {}),
      ]),
      'settings' => TrCard(
        child: column([
          TrSwitch('播放提示音', value: true, onChanged: (_) {}),
          TrSwitch('显示正文', value: false, onChanged: (_) {}),
          const TrNotice('已保存本次预览', tone: TrTone.success),
        ]),
      ),
      'records' || 'table' => TrTable<String>(
        columns: [
          TrTableColumn('名称', (v) => Text(v)),
          TrTableColumn('状态', (_) => const TrTag('可用', tone: TrTone.success)),
        ],
        rows: const ['设计系统', '图标库'],
      ),
      'grid' => const TrGrid(
        minWidth: 68,
        gap: 8,
        children: [
          TrCard(child: Center(child: Text('A'))),
          TrCard(child: Center(child: Text('B'))),
          TrCard(child: Center(child: Text('C'))),
        ],
      ),
      'masonry' => SizedBox(
        height: 126,
        child: TrMasonry(
          itemCount: 5,
          minWidth: 66,
          maxColumns: 3,
          gap: 6,
          animation: TrMasonryAnimation.none,
          itemBuilder: (context, index) => Container(
            height: [44.0, 62.0, 52.0, 72.0, 46.0][index],
            alignment: Alignment.topLeft,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Color.lerp(ui.canvas, ui.panel, .55),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ui.line),
            ),
            child: Text('${index + 1}', style: ui.caption),
          ),
        ),
      ),
      _ => item.demo,
    };
  }
}
