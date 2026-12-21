import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'controls.dart';
import 'surfaces.dart';
import 'theme.dart';

/// The owner sorts or fetches the rows in response to [TrTable.onSort].
class TrColumn<T> {
  const TrColumn(
    this.label,
    this.cell, {
    this.sortable = false,
    this.numeric = false,
  });
  final String label;
  final Widget Function(T row) cell;
  final bool sortable, numeric;
}

/// Horizontally scrollable table. Supply only the visible page for large sets.
class TrTable<T> extends StatelessWidget {
  const TrTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
    this.empty = const Text('暂无数据'),
  });
  final List<TrColumn<T>> columns;
  final List<T> rows;
  final int? sortColumnIndex;
  final bool sortAscending;
  final DataColumnSortCallback? onSort;
  final Widget empty;
  @override
  Widget build(BuildContext context) {
    assert(columns.isNotEmpty);
    return TrCard(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (_, box) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: box.hasBoundedWidth ? box.maxWidth : 0,
                ),
                child: DataTable(
                  headingRowColor: WidgetStatePropertyAll(context.ui.panel),
                  headingTextStyle: context.ui.caption.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  dataTextStyle: TextStyle(fontSize: 14, color: context.ui.ink),
                  headingRowHeight: 48,
                  horizontalMargin: 16,
                  columnSpacing: 24,
                  dataRowMinHeight: 48,
                  dataRowMaxHeight: double.infinity,
                  sortColumnIndex: sortColumnIndex,
                  sortAscending: sortAscending,
                  columns: [
                    for (final column in columns)
                      DataColumn(
                        label: Text(column.label),
                        numeric: column.numeric,
                        onSort: column.sortable ? onSort : null,
                      ),
                  ],
                  rows: [
                    for (final row in rows)
                      DataRow(
                        cells: [
                          for (final column in columns)
                            DataCell(column.cell(row)),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: empty),
            ),
        ],
      ),
    );
  }
}

/// Uses 1-based page numbers. Boundary buttons become disabled automatically.
class TrPagination extends StatelessWidget {
  const TrPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onChanged,
  }) : assert(page >= 1 && page <= pageCount);
  final int page, pageCount;
  final ValueChanged<int>? onChanged;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final edges = box.maxWidth >= 280;
      VoidCallback? go(int dest) =>
          onChanged == null || dest == page || dest < 1 || dest > pageCount
          ? null
          : () => onChanged!(dest);
      return Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (edges)
            TrToolButton(LucideIcons.chevronsLeft, '首页', go(1), size: 17),
          TrToolButton(LucideIcons.chevronLeft, '上一页', go(page - 1), size: 17),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                '$page / $pageCount',
                style: TextStyle(
                  color: context.ui.ink,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          TrToolButton(LucideIcons.chevronRight, '下一页', go(page + 1), size: 17),
          if (edges)
            TrToolButton(
              LucideIcons.chevronsRight,
              '末页',
              go(pageCount),
              size: 17,
            ),
        ],
      );
    },
  );
}

class TrBreadcrumbs extends StatelessWidget {
  const TrBreadcrumbs({super.key, required this.labels, this.onTap});
  final List<String> labels;
  final ValueChanged<int>? onTap;
  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final (index, label) in labels.indexed)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (index != 0)
              Icon(LucideIcons.chevronRight, size: 14, color: context.ui.muted),
            Flexible(
              child: index == labels.length - 1
                  ? Padding(
                      padding: const EdgeInsets.all(10),
                      child: Semantics(
                        selected: true,
                        child: Text(
                          label,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: context.ui.ink,
                          ),
                        ),
                      ),
                    )
                  : TextButton(
                      onPressed: onTap == null ? null : () => onTap!(index),
                      style: TextButton.styleFrom(
                        foregroundColor: context.ui.muted,
                        minimumSize: const Size(44, 44),
                      ),
                      child: Text(label),
                    ),
            ),
          ],
        ),
    ],
  );
}

/// A wrapping sequence of steps. Completed steps precede [current].
class TrSteps extends StatelessWidget {
  const TrSteps({
    super.key,
    required this.labels,
    required this.current,
    this.onChanged,
  });
  final List<String> labels;
  final int current;
  final ValueChanged<int>? onChanged;
  @override
  Widget build(BuildContext context) {
    assert(current >= 0 && current < labels.length);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (index, label) in labels.indexed)
          Semantics(
            selected: current == index,
            child: Material(
              color: current == index
                  ? context.selectionTint
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onChanged == null ? null : () => onChanged!(index),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: index <= current
                            ? context.accent
                            : context.ui.soft,
                        foregroundColor: index <= current
                            ? readableOn(context.accent)
                            : context.ui.muted,
                        child: index < current
                            ? const Icon(LucideIcons.check, size: 14)
                            : FittedBox(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                      ),
                      Flexible(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 14,
                            color: index <= current
                                ? context.ui.ink
                                : context.ui.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
