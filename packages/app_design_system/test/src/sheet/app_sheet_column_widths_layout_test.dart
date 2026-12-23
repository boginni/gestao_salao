import 'package:app_design_system/app_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const columnWidthsLayout = AppSheetColumnWidthsLayout();
  const columns = [
    AppSheetColumnRecord(label: 'Number', minWidth: 100, flex: 0),
    AppSheetColumnRecord(label: 'Client', minWidth: 200, flex: 2),
    AppSheetColumnRecord(label: 'Amount', minWidth: 100),
  ];

  test('given room to spare '
      'when the widths are laid out '
      'then the extra width is shared by flex', () {
    expect(columnWidthsLayout.widthsFor(columns, 700), [100, 400, 200]);
  });

  test('given less room than the minimum widths '
      'when the widths are laid out '
      'then every column shrinks by the same share', () {
    expect(columnWidthsLayout.widthsFor(columns, 200), [50, 100, 50]);
  });

  test('given columns that all have no flex '
      'when the widths are laid out '
      'then every column keeps its minimum width', () {
    const fixedColumns = [
      AppSheetColumnRecord(label: 'Number', minWidth: 100, flex: 0),
    ];

    expect(columnWidthsLayout.widthsFor(fixedColumns, 500), [100]);
  });

  test('given columns too wide for the room '
      'when the visible columns are chosen '
      'then the highest hiding priority goes first, until the rest fit', () {
    const hidableColumns = [
      AppSheetColumnRecord(label: 'Client', minWidth: 200),
      AppSheetColumnRecord(label: 'By', minWidth: 150, hidingPriority: 2),
      AppSheetColumnRecord(label: 'Date', minWidth: 100, hidingPriority: 1),
      AppSheetColumnRecord(label: 'Amount', minWidth: 100),
    ];

    expect(columnWidthsLayout.visibleIndexesFor(hidableColumns, 600), [
      0,
      1,
      2,
      3,
    ]);
    expect(columnWidthsLayout.visibleIndexesFor(hidableColumns, 450), [
      0,
      2,
      3,
    ]);
    expect(columnWidthsLayout.visibleIndexesFor(hidableColumns, 300), [0, 3]);
  });
}
