import '../entities/catalog_item_kind_enum.dart';
import '../entities/measure_type_enum.dart';

/// What creating or editing a catalog item sends.
class CatalogItemParams {
  const CatalogItemParams({
    required this.kind,
    required this.name,
    required this.description,
    required this.priceCents,
    this.measure = MeasureTypeEnum.unit,
    this.contentAmount = 1,
  });

  /// Null when none was chosen, which is invalid.
  final CatalogItemKindEnum? kind;

  final String name;

  final String description;

  /// Null when it was missing or not a whole number, which is invalid.
  final int? priceCents;

  final MeasureTypeEnum measure;

  /// Null when it was not a whole number, which is invalid.
  final int? contentAmount;

  @override
  bool operator ==(Object other) =>
      other is CatalogItemParams &&
      other.kind == kind &&
      other.name == name &&
      other.description == description &&
      other.priceCents == priceCents &&
      other.measure == measure &&
      other.contentAmount == contentAmount;

  @override
  int get hashCode => Object.hash(
    kind,
    name,
    description,
    priceCents,
    measure,
    contentAmount,
  );
}
