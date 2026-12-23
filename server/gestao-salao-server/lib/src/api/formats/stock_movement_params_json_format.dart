import '../../domain/dto/entities/stock_movement_direction_enum.dart';
import '../../domain/dto/params/stock_movement_params.dart';

class StockMovementParamsJsonFormat {
  const StockMovementParamsJsonFormat();

  StockMovementParams fromJson(Map<String, dynamic> json) {
    final directionCode = json['direction'];
    final quantity = json['quantity'];
    final reason = json['reason'];

    return StockMovementParams(
      direction: StockMovementDirectionEnum.values
          .where((direction) => direction.name == directionCode)
          .firstOrNull,
      quantity: quantity is int ? quantity : null,
      reason: reason is String ? reason : '',
    );
  }
}
