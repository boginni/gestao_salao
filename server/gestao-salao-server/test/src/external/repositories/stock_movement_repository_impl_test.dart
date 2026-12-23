import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/stock_movement_direction_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/stock_movement_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/stock_movement_params.dart';
import 'package:gestao_salao_server/src/domain/failures/catalog_item_not_found_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_stock_movement_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_stock_movement_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/stock_movement_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresStockMovementDatasource extends Mock
    implements PostgresStockMovementDatasource {}

class MockPostgresCatalogItemDatasource extends Mock
    implements PostgresCatalogItemDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

void main() {
  const workspaceId = 'workspace-id';
  const shampoo = CatalogItemEntity(
    id: 'shampoo-id',
    kind: CatalogItemKindEnum.product,
    name: 'Shampoo',
    description: '',
    priceCents: 3000,
  );
  const haircut = CatalogItemEntity(
    id: 'haircut-id',
    kind: CatalogItemKindEnum.service,
    name: 'Corte',
    description: '',
    priceCents: 8000,
  );
  const tenIncoming = StockMovementParams(
    direction: StockMovementDirectionEnum.incoming,
    quantity: 10,
    reason: ' Compra ',
  );
  final savedMovement = StockMovementEntity(
    id: 'movement-id',
    catalogItemId: 'shampoo-id',
    direction: StockMovementDirectionEnum.incoming,
    quantity: 10,
    reason: 'Compra',
    createdAt: DateTime.utc(2026, 12, 21),
    createdByEmail: 'a@x.com',
  );
  late MockPostgresStockMovementDatasource datasource;
  late MockPostgresCatalogItemDatasource catalogItems;
  late MockPostgresMemberDatasource members;
  late StockMovementRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(tenIncoming);
  });

  setUp(() {
    datasource = MockPostgresStockMovementDatasource();
    catalogItems = MockPostgresCatalogItemDatasource();
    members = MockPostgresMemberDatasource();
    repository = StockMovementRepositoryImpl(datasource, catalogItems, members);

    when(
      () => members.canManageMembers(workspaceId, userId: 'admin-id'),
    ).thenAnswer((_) async => true);
    when(
      () => members.canManageMembers(workspaceId, userId: 'worker-id'),
    ).thenAnswer((_) async => false);
    when(
      () => members.findRole(workspaceId, 'worker-id'),
    ).thenAnswer((_) async => MemberRoleEnum.worker);
    when(
      () => members.findRole(workspaceId, 'outsider-id'),
    ).thenAnswer((_) async => null);
    when(
      () => catalogItems.findById(workspaceId, 'shampoo-id'),
    ).thenAnswer((_) async => shampoo);
    when(
      () => catalogItems.findById(workspaceId, 'haircut-id'),
    ).thenAnswer((_) async => haircut);
    when(
      () => catalogItems.findById(workspaceId, 'missing-id'),
    ).thenAnswer((_) async => null);
  });

  test('given an admin and a product '
      'when they record stock coming in '
      'then it is saved with the reason trimmed', () async {
    when(
      () => datasource.insert(
        workspaceId,
        'shampoo-id',
        any(),
        createdByUserId: 'admin-id',
      ),
    ).thenAnswer((_) async => savedMovement);

    final result = await repository.record(
      workspaceId,
      'shampoo-id',
      tenIncoming,
      requestedByUserId: 'admin-id',
    );

    expect(result.success, savedMovement);
    verify(
      () => datasource.insert(
        workspaceId,
        'shampoo-id',
        const StockMovementParams(
          direction: StockMovementDirectionEnum.incoming,
          quantity: 10,
          reason: 'Compra',
        ),
        createdByUserId: 'admin-id',
      ),
    ).called(1);
  });

  test('given a service '
      'when stock is recorded for it '
      'then it is invalid and nothing is saved', () async {
    final result = await repository.record(
      workspaceId,
      'haircut-id',
      tenIncoming,
      requestedByUserId: 'admin-id',
    );

    expect(result.failure, isA<InvalidStockMovementParamsFailure>());
    verifyNever(
      () => datasource.insert(
        any(),
        any(),
        any(),
        createdByUserId: any(named: 'createdByUserId'),
      ),
    );
  });

  test('given a quantity of 0 or no direction '
      'when stock is recorded '
      'then both are invalid', () async {
    final zeroQuantity = await repository.record(
      workspaceId,
      'shampoo-id',
      const StockMovementParams(
        direction: StockMovementDirectionEnum.outgoing,
        quantity: 0,
        reason: '',
      ),
      requestedByUserId: 'admin-id',
    );
    final noDirection = await repository.record(
      workspaceId,
      'shampoo-id',
      const StockMovementParams(direction: null, quantity: 1, reason: ''),
      requestedByUserId: 'admin-id',
    );

    expect(zeroQuantity.failure, isA<InvalidStockMovementParamsFailure>());
    expect(noDirection.failure, isA<InvalidStockMovementParamsFailure>());
  });

  test('given a worker '
      'when they record stock '
      'then they are denied', () async {
    final result = await repository.record(
      workspaceId,
      'shampoo-id',
      tenIncoming,
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<WorkspaceAccessDeniedFailure>());
  });

  test('given a worker and an outsider '
      'when they list the movements of a product '
      'then the worker sees them and the outsider is denied', () async {
    when(
      () => datasource.findByItem(workspaceId, 'shampoo-id'),
    ).thenAnswer((_) async => [savedMovement]);

    final worker = await repository.findByItem(
      workspaceId,
      'shampoo-id',
      requestedByUserId: 'worker-id',
    );
    final outsider = await repository.findByItem(
      workspaceId,
      'shampoo-id',
      requestedByUserId: 'outsider-id',
    );

    expect(worker.success, [savedMovement]);
    expect(outsider.failure, isA<WorkspaceAccessDeniedFailure>());
  });

  test('given an item not in the workspace '
      'when its movements are listed '
      'then it is not found', () async {
    final result = await repository.findByItem(
      workspaceId,
      'missing-id',
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<CatalogItemNotFoundFailure>());
  });
}
