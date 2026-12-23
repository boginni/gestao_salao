import 'stock_movement_direction_enum.dart';

/// Products that came into or went out of stock. Never edited: a mistake is
/// fixed with a movement the other way.
class StockMovementEntity {
  const StockMovementEntity({
    required this.id,
    required this.direction,
    required this.quantity,
    required this.reason,
    required this.createdAt,
    required this.createdByEmail,
    this.catalogItemId = '',
    this.itemName = '',
  });

  final String id;

  final StockMovementDirectionEnum direction;

  final int quantity;

  final String reason;

  final DateTime createdAt;

  final String createdByEmail;

  final String catalogItemId;

  /// The product's name, for lists of every product's movements.
  final String itemName;
}
