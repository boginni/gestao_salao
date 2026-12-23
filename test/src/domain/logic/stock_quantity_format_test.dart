import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/stock_movement_direction_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/stock_movement_entity.dart';
import 'package:gestao_salao/src/domain/logic/stock_quantity_format.dart';

void main() {
  StockMovementEntity movement(
    StockMovementDirectionEnum direction,
    int quantity,
  ) {
    return StockMovementEntity(
      id: '$direction$quantity',
      direction: direction,
      quantity: quantity,
      reason: '',
      createdAt: DateTime.utc(2026, 12, 21),
      createdByEmail: '',
    );
  }

  test('given 10 in and 3 out '
      'when the stock is added up '
      'then 7 are in stock', () {
    const quantityFormat = StockQuantityFormat();

    final quantityInStock = quantityFormat.quantityInStockOf([
      movement(StockMovementDirectionEnum.incoming, 10),
      movement(StockMovementDirectionEnum.outgoing, 3),
    ]);

    expect(quantityInStock, 7);
  });

  test('given more out than in '
      'when the stock is added up '
      'then it is below 0', () {
    const quantityFormat = StockQuantityFormat();

    final quantityInStock = quantityFormat.quantityInStockOf([
      movement(StockMovementDirectionEnum.outgoing, 2),
    ]);

    expect(quantityInStock, -2);
  });
}
