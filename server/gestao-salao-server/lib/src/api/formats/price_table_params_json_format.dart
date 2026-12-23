import '../../domain/dto/params/item_price_params.dart';
import '../../domain/dto/params/price_table_params.dart';

class PriceTableParamsJsonFormat {
  const PriceTableParamsJsonFormat();

  PriceTableParams fromJson(Map<String, dynamic> json) {
    return PriceTableParams(name: json['name'] as String? ?? '');
  }

  ItemPriceParams itemPriceFromJson(Map<String, dynamic> json) {
    final priceCents = json['priceCents'];

    return ItemPriceParams(priceCents: priceCents is int ? priceCents : null);
  }
}
