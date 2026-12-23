/// One column of an `AppSheetWidget`: its header text and how wide it gets.
///
/// Every column gets [minWidth]; space left over is shared by [flex].
class AppSheetColumnRecord {
  const AppSheetColumnRecord({
    required this.label,
    this.minWidth = 120,
    this.flex = 1,
    this.isNumeric = false,
    this.hidingPriority = 0,
  });

  final String label;

  final double minWidth;

  final int flex;

  /// Aligns the header and cells to the end, so digits line up.
  final bool isNumeric;

  /// When the columns don't fit, the one with the highest priority is
  /// hidden first; 0 is never hidden.
  final int hidingPriority;
}
