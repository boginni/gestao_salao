import 'package:flutter/widgets.dart';

/// One row of an `AppSheetWidget`: one cell per column, in column order.
class AppSheetRowRecord {
  const AppSheetRowRecord({
    required this.cells,
    this.onTap,
  });

  final List<Widget> cells;

  final VoidCallback? onTap;
}
