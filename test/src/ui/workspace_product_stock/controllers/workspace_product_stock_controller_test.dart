import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/product_stock_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/stock_movement_direction_enum.dart';
import 'package:gestao_salao/src/domain/dto/params/stock_movement_params.dart';
import 'package:gestao_salao/src/domain/failures/invalid_route_params_failure.dart';
import 'package:gestao_salao/src/domain/repositories/stock_movement_repository.dart';
import 'package:gestao_salao/src/ui/workspace_product_stock/controllers/workspace_product_stock_controller.dart';
import 'package:gestao_salao/src/ui/workspace_product_stock/controllers/workspace_product_stock_store.dart';
import 'package:mocktail/mocktail.dart';

class MockStockMovementRepository extends Mock
    implements StockMovementRepository {}

void main() {
  const shampooStock = ProductStockEntity(
    product: CatalogItemEntity(
      id: 'shampoo-id',
      kind: CatalogItemKindEnum.product,
      name: 'Shampoo',
      description: '',
      priceCents: 3000,
    ),
    movements: [],
    quantityInStock: 0,
  );
  late MockStockMovementRepository repository;
  late WorkspaceProductStockStore store;

  setUpAll(() {
    registerFallbackValue(
      const StockMovementParams(
        direction: StockMovementDirectionEnum.incoming,
        quantity: 1,
        reason: '',
      ),
    );
  });

  setUp(() {
    repository = MockStockMovementRepository();
    store = WorkspaceProductStockStore();
    when(
      () => repository.findProductStock('workspace-id', 'shampoo-id'),
    ).thenAnswer((_) async => const Result.success(shampooStock));
  });

  tearDown(() => store.dispose());

  test('given no product id in the address '
      'when init runs '
      'then the store fails as an invalid address', () async {
    final controller = WorkspaceProductStockController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
      catalogItemId: null,
    );

    await controller.init();

    final state = store.state as WorkspaceProductStockStoreFailureState;
    expect(state.failure, isA<InvalidRouteParamsFailure>());
  });

  testWidgets('given 5 typed as coming in '
      'when it is recorded '
      'then it is sent, the form clears and the stock loads again', (
    tester,
  ) async {
    final controller = WorkspaceProductStockController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
      catalogItemId: 'shampoo-id',
    );
    when(
      () => repository.record('workspace-id', 'shampoo-id', any()),
    ).thenAnswer((_) async => const Result.success(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Form(key: store.formKey, child: const SizedBox()),
        ),
      ),
    );
    store.quantityController.text = '5';
    store.reasonController.text = 'Compra';

    await controller.record();

    verify(
      () => repository.record(
        'workspace-id',
        'shampoo-id',
        const StockMovementParams(
          direction: StockMovementDirectionEnum.incoming,
          quantity: 5,
          reason: 'Compra',
        ),
      ),
    ).called(1);
    expect(store.quantityController.text, isEmpty);
    expect(store.state, isA<WorkspaceProductStockStoreSuccessState>());
  });
}
