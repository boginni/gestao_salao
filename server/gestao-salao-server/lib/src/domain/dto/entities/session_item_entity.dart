/// A service or product used in a session.
class SessionItemEntity {
  const SessionItemEntity({
    required this.id,
    required this.catalogItemId,
    required this.name,
    required this.quantityUsed,
    required this.measure,
    required this.isTakenFromStock,
    required this.observations,
  });

  final String id;

  /// Empty for free text, or when the item was deleted from the catalog.
  final String catalogItemId;

  /// A copy of the item's name at the time, or the free text.
  final String name;

  /// In [measure]; null when it wasn't measured.
  final int? quantityUsed;

  /// The catalog item's measure code (`unit`, `milliliter`, `gram`); empty
  /// without one.
  final String measure;

  final bool isTakenFromStock;

  final String observations;
}
