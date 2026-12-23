import 'catalog_item_entity.dart';
import 'stock_movement_entity.dart';

/// A product with its movements, the newest first, and what they add up to.
class ProductStockEntity {
  const ProductStockEntity({
    required this.product,
    required this.movements,
    required this.quantityInStock,
  });

  final CatalogItemEntity product;

  final List<StockMovementEntity> movements;

  /// Can be below 0 when more went out than was recorded coming in.
  final int quantityInStock;
}
