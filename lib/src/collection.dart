import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'controls.dart';
import 'motion.dart';
import 'theme.dart';

/// A node's value identifies it across the entire hierarchy.
class TrTreeNode<T extends Object> {
  const TrTreeNode(
    this.value,
    this.label, {
    this.children = const [],
    this.icon,
  });
  final T value;
  final String label;
  final IconData? icon;
  final List<TrTreeNode<T>> children;
}

/// Uses independent, parent-controlled expansion and selection.
class TrTree<T extends Object> extends StatelessWidget {
  const TrTree({
    super.key,
    required this.nodes,
    required this.expanded,
    required this.onExpanded,
    this.selected,
    this.onSelected,
  });
  final List<TrTreeNode<T>> nodes;
  final Set<T> expanded;
  final ValueChanged<Set<T>> onExpanded;
  final T? selected;
  final ValueChanged<T>? onSelected;
  Iterable<Widget> _rows(
    BuildContext context,
    List<TrTreeNode<T>> entries,
    int depth,
  ) sync* {
    final ui = context.ui;
    for (final node in entries) {
      final branch = node.children.isNotEmpty;
      final open = expanded.contains(node.value);
      final active = selected == node.value;
      void toggle() {
        final result = Set<T>.of(expanded);
        if (open) {
          result.remove(node.value);
        } else {
          result.add(node.value);
        }
        onExpanded(result);
      }

      yield Semantics(
        key: ValueKey(node.value),
        selected: active,
        expanded: branch ? open : null,
        child: Material(
          clipBehavior: Clip.antiAlias,
          color: active ? context.selectionTint : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onSelected != null
                ? () => onSelected!(node.value)
                : branch
                ? toggle
                : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: [
                  SizedBox(width: 16.0 * depth.clamp(0, 6)),
                  if (branch)
                    TrToolButton(
                      open ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                      open ? '折叠' : '展开',
                      toggle,
                      size: 15,
                    )
                  else
                    const SizedBox(width: 44),
                  Icon(
                    node.icon ??
                        (branch ? LucideIcons.folder : LucideIcons.file),
                    size: 16,
                    color: active ? context.accent : ui.muted,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      node.label,
                      style: TextStyle(
                        fontSize: 14,
                        color: active ? context.accent : ui.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
      );
      if (branch && open) yield* _rows(context, node.children, depth + 1);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: _rows(context, nodes, 0).toList(),
  );
}

/// A finite, swipeable collection. Never advances without user input.
class TrCarousel extends StatefulWidget {
  const TrCarousel({
    super.key,
    required this.children,
    this.height = 176,
    this.initialPage = 0,
    this.onChanged,
  }) : assert(height > 0 && initialPage >= 0);
  final List<Widget> children;
  final double height;
  final int initialPage;
  final ValueChanged<int>? onChanged;
  @override
  State<TrCarousel> createState() => _TrCarouselState();
}

class _TrCarouselState extends State<TrCarousel> {
  late int page = widget.initialPage;
  late final controller = PageController(initialPage: page, keepPage: false);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(TrCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (page >= widget.children.length) {
      page = widget.children.isEmpty ? 0 : widget.children.length - 1;
      // Avoid dispatching scroll callbacks while the parent is rebuilding.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && controller.hasClients) controller.jumpToPage(page);
      });
    }
  }

  void go(int index) {
    if (context.motion == Duration.zero) {
      controller.jumpToPage(index);
    } else {
      controller.animateToPage(
        index,
        duration: context.motion,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.children.isEmpty) return const SizedBox.shrink();
    assert(page < widget.children.length);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: PageView(
              controller: controller,
              onPageChanged: (i) {
                setState(() => page = i);
                widget.onChanged?.call(i);
              },
              children: widget.children,
            ),
          ),
        ),
        if (widget.children.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TrToolButton(
                LucideIcons.chevronLeft,
                '上一项',
                page == 0 ? null : () => go(page - 1),
                size: 16,
              ),
              Flexible(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    '${page + 1} / ${widget.children.length}',
                    style: context.ui.caption,
                  ),
                ),
              ),
              TrToolButton(
                LucideIcons.chevronRight,
                '下一项',
                page >= widget.children.length - 1 ? null : () => go(page + 1),
                size: 16,
              ),
            ],
          ),
      ],
    );
  }
}
