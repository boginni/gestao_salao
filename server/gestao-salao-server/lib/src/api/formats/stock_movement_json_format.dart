import '../../domain/dto/entities/stock_movement_entity.dart';

class StockMovementJsonFormat {
  const StockMovementJsonFormat();

  Map<String, dynamic> toJson(StockMovementEntity movement) {
    return {
      'id': movement.id,
      'catalogItemId': movement.catalogItemId,
      'itemName': movement.itemName,
      'direction': movement.direction.name,
      'quantity': movement.quantity,
      'reason': movement.reason,
      'createdAt': movement.createdAt.toIso8601String(),
      'createdByEmail': movement.createdByEmail,
    };
  }
}
