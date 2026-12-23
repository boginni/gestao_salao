import '../entities/stock_movement_direction_enum.dart';

/// What recording a stock movement sends.
class StockMovementParams {
  const StockMovementParams({
    required this.direction,
    required this.quantity,
    required this.reason,
  });

  /// Null when none was chosen, which is invalid.
  final StockMovementDirectionEnum? direction;

  /// Null when it was missing or not a whole number, which is invalid.
  final int? quantity;

  final String reason;

  @override
  bool operator ==(Object other) =>
      other is StockMovementParams &&
      other.direction == direction &&
      other.quantity == quantity &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(direction, quantity, reason);
}
