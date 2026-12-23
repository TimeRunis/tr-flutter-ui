import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';
import 'column.dart';

import 'controls.dart';
import 'motion.dart';
import 'row.dart';
import 'theme.dart';
import 'display.dart';
import 'text.dart';

/// A node's value identifies it across the entire hierarchy.
class TrTreeNode<T extends Object> {
  const TrTreeNode(
    this.value,
    this.label, {
    this.children = const [],
    this.icon,
    this.labelWidget,
  });
  final T value;
  final String label;
  final IconData? icon;
  final Widget? labelWidget;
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
        expanded: branch ? open : null,
        child: TrRow(
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: context.trAdaptive.space(16.0 * depth.clamp(0, 6)),
              ),
              if (branch)
                TrToolButton(
                  open ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                  open ? '折叠' : '展开',
                  toggle,
                  size: 15,
                )
              else
                SizedBox(width: context.trAdaptive.componentSize(44)),
              TrIcon(
                node.icon ?? (branch ? LucideIcons.folder : LucideIcons.file),
                size: 16,
                color: active ? context.accent : ui.muted,
              ),
            ],
          ),
          title: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: active ? context.accent : ui.ink,
            ),
            child: node.labelWidget ?? TrText(node.label, autoContrast: false),
          ),
          onTap: onSelected != null
              ? () => onSelected!(node.value)
              : branch
              ? toggle
              : null,
          selected: active,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          spacing: 9,
          minHeight: 44,
          borderRadius: BorderRadius.circular(10),
          backgroundColor: active ? context.selectionTint : Colors.transparent,
          borderColor: Colors.transparent,
        ),
      );
      if (branch && open) yield* _rows(context, node.children, depth + 1);
    }
  }

  @override
  Widget build(BuildContext context) => TrColumn(
    mainAxisSize: MainAxisSize.min,
    spacing: 0,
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
    return TrColumn(
      mainAxisSize: MainAxisSize.min,
      spacing: 0,
      children: [
        SizedBox(
          height: context.trAdaptive.componentSize(widget.height),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              context.trAdaptive.componentSize(16),
            ),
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
                  child: TrText(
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
