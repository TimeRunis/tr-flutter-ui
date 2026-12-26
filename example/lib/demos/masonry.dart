import 'package:material_ui/material_ui.dart';
import 'package:tr_flutter_ui/tr_flutter_ui.dart';

class MasonryDemo extends StatefulWidget {
  const MasonryDemo({super.key});
  @override
  State<MasonryDemo> createState() => _MasonryDemoState();
}

class _MasonryDemoState extends State<MasonryDemo> {
  static const _heights = [92.0, 150.0, 118.0, 76.0, 134.0, 104.0, 162.0];
  static const _animations = [
    TrMasonryAnimation.fade,
    TrMasonryAnimation.reflow,
    TrMasonryAnimation.none,
  ];
  static const _animationLabels = ['淡入', '逐项重排', '无动画'];
  static const _pageSize = 8;
  static const _maxItems = 32;
  final _items = List<int>.generate(12, (index) => index);
  bool _loading = false;
  bool _hasMore = true;
  bool _narrow = false;
  bool _lazy = true;
  int _animation = 0;

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    setState(() {
      final next = (_items.length + _pageSize).clamp(0, _maxItems);
      _items.addAll([
        for (var index = _items.length; index < next; index++) index,
      ]);
      _hasMore = _items.length < _maxItems;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return SizedBox(
      height: 400,
      child: Column(
        children: [
          TrTabs(
            _animationLabels,
            _animation,
            (index) => setState(() => _animation = index),
          ),
          const SizedBox(height: 10),
          TrButton(
            _narrow ? '恢复宽度' : '收窄宽度',
            style: TrButtonStyle.secondary,
            icon: LucideIcons.columns3,
            onPressed: () => setState(() => _narrow = !_narrow),
          ),
          TrSwitch(
            '懒加载',
            value: _lazy,
            onChanged: (value) => setState(() => _lazy = value),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: _narrow
                      ? constraints.maxWidth * .6
                      : constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: TrMasonry(
                    animation: _animations[_animation],
                    lazy: _lazy,
                    minWidth: 110,
                    maxColumns: 3,
                    gap: 10,
                    loadMoreThreshold: 120,
                    padding: const EdgeInsets.only(bottom: 4),
                    itemCount: _items.length,
                    itemBuilder: (_, index) {
                      final id = _items[index];
                      final height = _heights[index % _heights.length];
                      return Container(
                        height: height,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            ui.canvas,
                            ui.panel,
                            .42 + (id % 3) * .14,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: ui.line),
                        ),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            '${id + 1}',
                            style: TextStyle(color: ui.muted, fontSize: 12),
                          ),
                        ),
                      );
                    },
                    onLoadMore: _loadMore,
                    hasMore: _hasMore,
                    loading: _loading,
                    endLabelWidget: const Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        TrIcon(LucideIcons.circleCheck, size: 14),
                        TrText('所有内容已加载', autoContrast: false),
                      ],
                    ),
                    empty: const TrEmptyView('暂无内容', icon: LucideIcons.image),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
