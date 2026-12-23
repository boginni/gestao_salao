import '../../../domain/dto/entities/stock_movement_direction_enum.dart';
import '../../../domain/dto/entities/stock_movement_entity.dart';

class StockMovementModel extends StockMovementEntity {
  const StockMovementModel({
    required super.id,
    required super.catalogItemId,
    required super.direction,
    required super.quantity,
    required super.reason,
    required super.createdAt,
    required super.createdByEmail,
    super.itemName,
  });

  factory StockMovementModel.fromColumns(Map<String, dynamic> columns) {
    return StockMovementModel(
      id: columns['id'].toString(),
      catalogItemId: columns['item_id'].toString(),
      direction: StockMovementDirectionEnum.values.byName(
        columns['direction'] as String,
      ),
      quantity: columns['quantity'] as int,
      reason: columns['reason'] as String,
      createdAt: (columns['created_at'] as DateTime).toUtc(),
      createdByEmail: columns['created_by_email'] as String? ?? '',
      itemName: columns['item_name'] as String? ?? '',
    );
  }
}
