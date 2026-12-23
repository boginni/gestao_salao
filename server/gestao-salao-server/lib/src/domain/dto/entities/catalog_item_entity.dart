import 'catalog_item_kind_enum.dart';
import 'measure_type_enum.dart';

/// A service or product the salon sells.
class CatalogItemEntity {
  const CatalogItemEntity({
    required this.id,
    required this.kind,
    required this.name,
    required this.description,
    required this.priceCents,
    this.measure = MeasureTypeEnum.unit,
    this.contentAmount = 1,
  });

  final String id;

  final CatalogItemKindEnum kind;

  final String name;

  final String description;

  final int priceCents;

  /// What stock and use are counted in.
  final MeasureTypeEnum measure;

  /// How much of [measure] one package holds: 1000 for a 1000 ml bottle.
  final int contentAmount;

  @override
  bool operator ==(Object other) =>
      other is CatalogItemEntity &&
      other.id == id &&
      other.kind == kind &&
      other.name == name &&
      other.description == description &&
      other.priceCents == priceCents &&
      other.measure == measure &&
      other.contentAmount == contentAmount;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    name,
    description,
    priceCents,
    measure,
    contentAmount,
  );
}
