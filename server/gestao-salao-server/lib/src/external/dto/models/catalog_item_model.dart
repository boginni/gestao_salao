import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/dto/entities/measure_type_enum.dart';

class CatalogItemModel extends CatalogItemEntity {
  const CatalogItemModel({
    required super.id,
    required super.kind,
    required super.name,
    required super.description,
    required super.priceCents,
    super.measure,
    super.contentAmount,
  });

  factory CatalogItemModel.fromColumns(Map<String, dynamic> columns) {
    return CatalogItemModel(
      id: columns['id'].toString(),
      kind: CatalogItemKindEnum.values.byName(columns['kind'] as String),
      name: columns['name'] as String,
      description: columns['description'] as String,
      priceCents: columns['price_cents'] as int,
      measure: MeasureTypeEnum.values.byName(columns['measure'] as String),
      contentAmount: columns['content_amount'] as int,
    );
  }

  Map<String, dynamic> toChangeData() {
    return {
      'kind': kind.name,
      'name': name,
      'description': description,
      'defaultPriceCents': priceCents,
      'measure': measure.name,
      'contentAmount': contentAmount,
    };
  }
}
