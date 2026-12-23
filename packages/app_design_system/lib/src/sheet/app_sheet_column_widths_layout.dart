import 'records/app_sheet_column_record.dart';

/// Fits a sheet's columns in its width, so the sheet never scrolls inside
/// the page.
class AppSheetColumnWidthsLayout {
  const AppSheetColumnWidthsLayout();

  double minimumWidthOf(Iterable<AppSheetColumnRecord> columns) {
    return columns.fold(0, (total, column) => total + column.minWidth);
  }

  /// The indexes of the columns shown in [availableWidth]: hidable columns
  /// go, the highest [AppSheetColumnRecord.hidingPriority] first, until the
  /// rest fit.
  List<int> visibleIndexesFor(
    List<AppSheetColumnRecord> columns,
    double availableWidth,
  ) {
    final visibleIndexes = [
      for (var index = 0; index < columns.length; index++) index,
    ];

    while (true) {
      final visibleColumns = visibleIndexes.map((index) => columns[index]);
      final isTooWide = minimumWidthOf(visibleColumns) > availableWidth;
      final hidableIndexes = visibleIndexes.where(
        (index) => columns[index].hidingPriority > 0,
      );

      if (isTooWide == false || hidableIndexes.isEmpty) {
        return visibleIndexes;
      }

      final firstToHide = hidableIndexes.reduce(
        (hidden, candidate) =>
            columns[candidate].hidingPriority >= columns[hidden].hidingPriority
            ? candidate
            : hidden,
      );

      visibleIndexes.remove(firstToHide);
    }
  }

  /// Each column's width when the sheet has [availableWidth]. Extra width is
  /// shared by flex; below the minimum widths, every column shrinks by the
  /// same share instead.
  List<double> widthsFor(
    List<AppSheetColumnRecord> columns,
    double availableWidth,
  ) {
    final minimumWidth = minimumWidthOf(columns);
    final extraWidth = availableWidth - minimumWidth;
    final totalFlex = columns.fold(0, (total, column) => total + column.flex);
    final isNarrowerThanMinimum = extraWidth < 0 && minimumWidth > 0;
    final hasExtraWidthToShare = extraWidth > 0 && totalFlex > 0;

    if (isNarrowerThanMinimum) {
      final shrinkShare = availableWidth / minimumWidth;

      return [for (final column in columns) column.minWidth * shrinkShare];
    }

    if (hasExtraWidthToShare == false) {
      return [for (final column in columns) column.minWidth];
    }

    return [
      for (final column in columns)
        column.minWidth + extraWidth * column.flex / totalFlex,
    ];
  }
}
