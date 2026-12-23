import 'catalog_item_entity.dart';
import 'price_table_entity.dart';

/// Every price table of a workspace with every catalog item's price in each,
/// so switching tables needs no loading.
class PriceSheetEntity {
  const PriceSheetEntity({
    required this.priceTables,
    required this.catalogItems,
    required this.priceCentsByTableIdAndItemId,
  });

  /// The default table first.
  final List<PriceTableEntity> priceTables;

  final List<CatalogItemEntity> catalogItems;

  final Map<String, Map<String, int>> priceCentsByTableIdAndItemId;

  /// The default table when [priceTableId] isn't one of them, such as an
  /// empty id.
  PriceTableEntity priceTableOrDefault(String priceTableId) {
    final priceTable = priceTables
        .where((priceTable) => priceTable.id == priceTableId)
        .firstOrNull;

    return priceTable ?? priceTables.first;
  }

  /// Null when the item has no price in that table.
  int? priceCentsOf(String priceTableId, String catalogItemId) {
    return priceCentsByTableIdAndItemId[priceTableId]?[catalogItemId];
  }
}
