import 'package:gestao_salao_server/src/domain/dto/entities/item_price_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/price_table_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/item_price_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/price_table_params.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_price_table_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/price_table_not_found_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_price_table_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/price_table_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresPriceTableDatasource extends Mock
    implements PostgresPriceTableDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

void main() {
  const workspaceId = 'workspace-id';
  const clubTable = PriceTableEntity(
    id: 'club-id',
    name: 'Clube',
    isDefault: false,
  );
  late MockPostgresPriceTableDatasource datasource;
  late MockPostgresMemberDatasource members;
  late PriceTableRepositoryImpl repository;

  setUp(() {
    datasource = MockPostgresPriceTableDatasource();
    members = MockPostgresMemberDatasource();
    repository = PriceTableRepositoryImpl(datasource, members);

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
  });

  test('given an admin and a name with spaces '
      'when they create a table '
      'then it is saved trimmed, by them', () async {
    when(
      () =>
          datasource.insert(workspaceId, 'Clube', changedByUserId: 'admin-id'),
    ).thenAnswer((_) async => clubTable);

    final result = await repository.create(
      workspaceId,
      const PriceTableParams(name: '  Clube '),
      requestedByUserId: 'admin-id',
    );

    expect(result.success, clubTable);
  });

  test('given an empty name '
      'when a table is created '
      'then it is refused', () async {
    final result = await repository.create(
      workspaceId,
      const PriceTableParams(name: '   '),
      requestedByUserId: 'admin-id',
    );

    expect(result.failure, isA<InvalidPriceTableParamsFailure>());
  });

  test('given a worker '
      'when they create a table or set a price '
      'then access is denied, though they can list', () async {
    when(
      () => datasource.findByWorkspace(workspaceId),
    ).thenAnswer((_) async => [clubTable]);

    final createResult = await repository.create(
      workspaceId,
      const PriceTableParams(name: 'Clube'),
      requestedByUserId: 'worker-id',
    );
    final priceResult = await repository.setPrice(
      workspaceId,
      'club-id',
      'item-id',
      const ItemPriceParams(priceCents: 100),
      requestedByUserId: 'worker-id',
    );
    final listResult = await repository.findByWorkspace(
      workspaceId,
      requestedByUserId: 'worker-id',
    );

    expect(createResult.failure, isA<WorkspaceAccessDeniedFailure>());
    expect(priceResult.failure, isA<WorkspaceAccessDeniedFailure>());
    expect(listResult.success, [clubTable]);
  });

  test('given someone outside the workspace '
      'when they list its tables '
      'then access is denied', () async {
    final result = await repository.findByWorkspace(
      workspaceId,
      requestedByUserId: 'outsider-id',
    );

    expect(result.failure, isA<WorkspaceAccessDeniedFailure>());
  });

  test('given a negative or missing price '
      'when it is set '
      'then it is refused', () async {
    for (final priceCents in [-1, null]) {
      final result = await repository.setPrice(
        workspaceId,
        'club-id',
        'item-id',
        ItemPriceParams(priceCents: priceCents),
        requestedByUserId: 'admin-id',
      );

      expect(result.failure, isA<InvalidPriceTableParamsFailure>());
    }
  });

  test('given a table or item not in the workspace '
      'when a price is set '
      'then it is not found', () async {
    when(
      () => datasource.setPrice(
        workspaceId,
        'club-id',
        'missing-item-id',
        100,
        changedByUserId: 'admin-id',
      ),
    ).thenAnswer((_) async => null);

    final result = await repository.setPrice(
      workspaceId,
      'club-id',
      'missing-item-id',
      const ItemPriceParams(priceCents: 100),
      requestedByUserId: 'admin-id',
    );

    expect(result.failure, isA<PriceTableNotFoundFailure>());
  });

  test('given a member and a table that is not in the workspace '
      'when its prices are listed '
      'then it is not found', () async {
    when(
      () => datasource.exists(workspaceId, 'missing-id'),
    ).thenAnswer((_) async => false);

    final result = await repository.findPrices(
      workspaceId,
      'missing-id',
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<PriceTableNotFoundFailure>());
  });

  test('given an admin '
      'when they set a price '
      'then the datasource saves it by them', () async {
    const itemPrice = ItemPriceEntity(catalogItemId: 'item-id', priceCents: 90);
    when(
      () => datasource.setPrice(
        workspaceId,
        'club-id',
        'item-id',
        90,
        changedByUserId: 'admin-id',
      ),
    ).thenAnswer((_) async => itemPrice);

    final result = await repository.setPrice(
      workspaceId,
      'club-id',
      'item-id',
      const ItemPriceParams(priceCents: 90),
      requestedByUserId: 'admin-id',
    );

    expect(result.success, itemPrice);
  });
}
