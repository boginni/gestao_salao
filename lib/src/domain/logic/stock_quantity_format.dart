import '../dto/entities/stock_movement_direction_enum.dart';
import '../dto/entities/stock_movement_entity.dart';

class StockQuantityFormat {
  const StockQuantityFormat();

  /// What came in minus what went out.
  int quantityInStockOf(List<StockMovementEntity> movements) {
    var quantityInStock = 0;

    for (final movement in movements) {
      final isIncoming =
          movement.direction == StockMovementDirectionEnum.incoming;

      quantityInStock += isIncoming ? movement.quantity : -movement.quantity;
    }

    return quantityInStock;
  }
}
