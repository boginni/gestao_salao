import '../../domain/dto/entities/catalog_item_entity.dart';

class CatalogItemJsonFormat {
  const CatalogItemJsonFormat();

  Map<String, dynamic> toJson(CatalogItemEntity catalogItem) {
    return {
      'id': catalogItem.id,
      'kind': catalogItem.kind.name,
      'name': catalogItem.name,
      'description': catalogItem.description,
      'priceCents': catalogItem.priceCents,
      'measure': catalogItem.measure.name,
      'contentAmount': catalogItem.contentAmount,
    };
  }
}
