class SessionItemParams {
  const SessionItemParams({
    required this.catalogItemId,
    required this.name,
    required this.quantityUsed,
    required this.isTakenFromStock,
    required this.observations,
  });

  /// Empty for free text.
  final String catalogItemId;

  /// The free text; ignored with a catalog item, whose name is copied.
  final String name;

  final int? quantityUsed;

  /// Takes [quantityUsed] out of the product's stock, as a movement of its
  /// own.
  final bool isTakenFromStock;

  final String observations;
}
