import '../../domain/dto/entities/item_price_entity.dart';
import '../../domain/dto/entities/price_table_entity.dart';

class PriceTableJsonFormat {
  const PriceTableJsonFormat();

  Map<String, dynamic> toJson(PriceTableEntity priceTable) {
    return {
      'id': priceTable.id,
      'name': priceTable.name,
      'isDefault': priceTable.isDefault,
    };
  }

  Map<String, dynamic> itemPriceToJson(ItemPriceEntity itemPrice) {
    return {
      'catalogItemId': itemPrice.catalogItemId,
      'priceCents': itemPrice.priceCents,
    };
  }
}
