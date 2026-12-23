import '../../../domain/dto/entities/stock_movement_direction_enum.dart';
import '../../../domain/dto/entities/stock_movement_entity.dart';

class StockMovementModel extends StockMovementEntity {
  const StockMovementModel({
    required super.id,
    required super.direction,
    required super.quantity,
    required super.reason,
    required super.createdAt,
    required super.createdByEmail,
    super.catalogItemId,
    super.itemName,
  });

  /// The server only saves known directions, so an unknown one means this app
  /// is older than the server: it reads as `outgoing`, which never shows more
  /// stock than there is.
  factory StockMovementModel.fromJson(Map<String, dynamic> json) {
    return StockMovementModel(
      id: json['id'] as String? ?? '',
      direction:
          StockMovementDirectionEnum.values.asNameMap()[json['direction']] ??
          StockMovementDirectionEnum.outgoing,
      quantity: json['quantity'] as int? ?? 0,
      reason: json['reason'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      createdByEmail: json['createdByEmail'] as String? ?? '',
      catalogItemId: json['catalogItemId'] as String? ?? '',
      itemName: json['itemName'] as String? ?? '',
    );
  }
}
