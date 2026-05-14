import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class EMColumn<T> {
  final String label;
  final double? width;
  final bool sortable;
  final Widget Function(T item) builder;

  const EMColumn({
    required this.label,
    required this.builder,
    this.width,
    this.sortable = false,
  });
}

class EMDataTable<T> extends StatefulWidget {
  final List<EMColumn<T>> columns;
  final List<T> rows;
  final String? emptyMessage;
  final String? emptySubtitle;
  final IconData? emptyIcon;
  final void Function(T item)? onRowTap;

  const EMDataTable({
    required this.columns,
    required this.rows,
    this.emptyMessage,
    this.emptySubtitle,
    this.emptyIcon,
    this.onRowTap,
    super.key,
  });

  @override
  State<EMDataTable<T>> createState() => _EMDataTableState<T>();
}

class _EMDataTableState<T> extends State<EMDataTable<T>> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildHeader(),
          const Divider(height: 1, color: AppColors.border),
          if (widget.rows.isEmpty)
            _buildEmpty()
          else
            _buildRows(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: widget.columns.map((col) {
          final cell = Text(
            col.label.toUpperCase(),
            style: AppTextStyles.labelSmall,
          );
          return col.width != null
              ? SizedBox(width: col.width, child: cell)
              : Expanded(child: cell);
        }).toList(),
      ),
    );
  }

  Widget _buildRows() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.rows.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1, color: AppColors.divider),
      itemBuilder: (context, i) {
        final item = widget.rows[i];
        final hovered = _hoveredIndex == i;

        return MouseRegion(
          cursor: widget.onRowTap != null
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _hoveredIndex = i),
          onExit: (_) => setState(() => _hoveredIndex = null),
          child: GestureDetector(
            onTap: widget.onRowTap != null ? () => widget.onRowTap!(item) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              color: hovered ? AppColors.surface : AppColors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: widget.columns.map((col) {
                  final cell = col.builder(item);
                  return col.width != null
                      ? SizedBox(width: col.width, child: cell)
                      : Expanded(child: cell);
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                widget.emptyIcon ?? Icons.inbox_outlined,
                size: 22,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.emptyMessage ?? 'No records found',
              style: AppTextStyles.h3,
            ),
            if (widget.emptySubtitle != null) ...[
              const SizedBox(height: 4),
              Text(widget.emptySubtitle!, style: AppTextStyles.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
