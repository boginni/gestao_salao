import '../../../domain/dto/entities/item_price_entity.dart';

class ItemPriceModel extends ItemPriceEntity {
  const ItemPriceModel({
    required super.catalogItemId,
    required super.priceCents,
  });

  factory ItemPriceModel.fromColumns(Map<String, dynamic> columns) {
    return ItemPriceModel(
      catalogItemId: columns['item_id'].toString(),
      priceCents: columns['price_cents'] as int,
    );
  }
}
