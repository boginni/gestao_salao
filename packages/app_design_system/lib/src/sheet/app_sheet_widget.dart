import 'package:flutter/material.dart';

import 'records/app_sheet_column_record.dart';
import 'app_sheet_column_widths_layout.dart';
import 'records/app_sheet_row_record.dart';

/// A spreadsheet-like list: a header row and one tappable row per item,
/// with columns that line up. It never scrolls inside the page: the page
/// scrolls it with its other sections, and columns that don't fit the width
/// are hidden by their `hidingPriority`.
class AppSheetWidget extends StatelessWidget {
  const AppSheetWidget({
    super.key,
    required this.columns,
    required this.rows,
    this.columnWidthsLayout = const AppSheetColumnWidthsLayout(),
    this.rowHeight = 56,
    this.headerHeight = 48,
    this.cellPadding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final List<AppSheetColumnRecord> columns;

  final List<AppSheetRowRecord> rows;

  final AppSheetColumnWidthsLayout columnWidthsLayout;

  final double rowHeight;

  final double headerHeight;

  final EdgeInsets cellPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final headerStyle = theme.textTheme.labelLarge?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final cellStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurface,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final visibleIndexes = columnWidthsLayout.visibleIndexesFor(
          columns,
          constraints.maxWidth,
        );
        final visibleColumns = [
          for (final index in visibleIndexes) columns[index],
        ];
        final widths = columnWidthsLayout.widthsFor(
          visibleColumns,
          constraints.maxWidth,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: colorScheme.surfaceContainerHighest,
              child: SizedBox(
                height: headerHeight,
                child: Row(
                  children: [
                    for (
                      var position = 0;
                      position < visibleColumns.length;
                      position++
                    )
                      _AppSheetCellWidget(
                        width: widths[position],
                        padding: cellPadding,
                        isNumeric: visibleColumns[position].isNumeric,
                        textStyle: headerStyle,
                        child: Text(visibleColumns[position].label),
                      ),
                  ],
                ),
              ),
            ),

            for (final row in rows) ...[
              const Divider(height: 1),
              InkWell(
                onTap: row.onTap,
                child: SizedBox(
                  height: rowHeight,
                  child: Row(
                    children: [
                      for (
                        var position = 0;
                        position < visibleIndexes.length;
                        position++
                      )
                        _AppSheetCellWidget(
                          width: widths[position],
                          padding: cellPadding,
                          isNumeric: visibleColumns[position].isNumeric,
                          textStyle: cellStyle,
                          child: row.cells[visibleIndexes[position]],
                        ),
                    ],
                  ),
                ),
              ),
            ],

            const Divider(height: 1),
          ],
        );
      },
    );
  }
}

class _AppSheetCellWidget extends StatelessWidget {
  const _AppSheetCellWidget({
    required this.width,
    required this.padding,
    required this.isNumeric,
    required this.textStyle,
    required this.child,
  });

  final double width;

  final EdgeInsets padding;

  final bool isNumeric;

  final TextStyle? textStyle;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final alignment = isNumeric
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;

    return SizedBox(
      width: width,
      child: Padding(
        padding: padding,
        child: Align(
          alignment: alignment,
          child: DefaultTextStyle.merge(
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: child,
          ),
        ),
      ),
    );
  }
}
