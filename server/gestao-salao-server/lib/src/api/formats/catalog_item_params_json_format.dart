import '../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../domain/dto/entities/measure_type_enum.dart';
import '../../domain/dto/params/catalog_item_params.dart';

/// Missing or mistyped fields become empty or null, for the repository to
/// refuse. A price must be a whole number of cents. Without a measure the
/// item is counted in units, one per package.
class CatalogItemParamsJsonFormat {
  const CatalogItemParamsJsonFormat();

  CatalogItemParams fromJson(Map<String, dynamic> json) {
    final priceCents = json['priceCents'];
    final contentAmount = json['contentAmount'] ?? 1;

    return CatalogItemParams(
      kind: CatalogItemKindEnum.values.asNameMap()[json['kind']],
      name: textOf(json['name']),
      description: textOf(json['description']),
      priceCents: priceCents is int ? priceCents : null,
      measure:
          MeasureTypeEnum.values.asNameMap()[json['measure']] ??
          MeasureTypeEnum.unit,
      contentAmount: contentAmount is int ? contentAmount : null,
    );
  }

  String textOf(Object? jsonValue) => jsonValue is String ? jsonValue : '';
}
