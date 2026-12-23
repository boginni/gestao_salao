class SessionItemParams {
  const SessionItemParams({
    required this.catalogItemId,
    required this.name,
    required this.quantityUsed,
    required this.isTakenFromStock,
    required this.observations,
  });

  /// Empty for free text; the server copies the item's own name otherwise.
  final String catalogItemId;

  final String name;

  /// Null when it wasn't measured or wasn't a whole number.
  final int? quantityUsed;

  /// Takes [quantityUsed] out of the product's stock.
  final bool isTakenFromStock;

  final String observations;
}
