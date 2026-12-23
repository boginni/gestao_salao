import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_catalog_item_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/catalog_item_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresCatalogItemDatasource extends Mock
    implements PostgresCatalogItemDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

void main() {
  const workspaceId = 'workspace-id';
  const params = CatalogItemParams(
    kind: CatalogItemKindEnum.service,
    name: 'Corte',
    description: '',
    priceCents: 8000,
  );
  const savedItem = CatalogItemEntity(
    id: 'item-id',
    kind: CatalogItemKindEnum.service,
    name: 'Corte',
    description: '',
    priceCents: 8000,
  );

  late MockPostgresCatalogItemDatasource datasource;
  late MockPostgresMemberDatasource members;
  late CatalogItemRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(params);
  });

  setUp(() {
    datasource = MockPostgresCatalogItemDatasource();
    members = MockPostgresMemberDatasource();
    repository = CatalogItemRepositoryImpl(datasource, members);
  });

  test('given a worker '
      'when they list the catalog '
      'then they see it', () async {
    when(
      () => members.findRole(workspaceId, 'worker-id'),
    ).thenAnswer((_) async => MemberRoleEnum.worker);
    when(
      () => datasource.findByWorkspace(workspaceId),
    ).thenAnswer((_) async => [savedItem]);

    final result = await repository.findByWorkspace(
      workspaceId,
      requestedByUserId: 'worker-id',
    );

    expect(result.success, [savedItem]);
  });

  test('given a worker '
      'when they create an item '
      'then they are denied', () async {
    when(
      () => members.canManageMembers(workspaceId, userId: 'worker-id'),
    ).thenAnswer((_) async => false);

    final result = await repository.create(
      workspaceId,
      params,
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<WorkspaceAccessDeniedFailure>());
    verifyNever(
      () => datasource.insert(
        any(),
        any(),
        changedByUserId: any(named: 'changedByUserId'),
      ),
    );
  });

  test('given a negative price '
      'when an item is created '
      'then it is refused before saving', () async {
    final result = await repository.create(
      workspaceId,
      const CatalogItemParams(
        kind: CatalogItemKindEnum.product,
        name: 'Shampoo',
        description: '',
        priceCents: -1,
      ),
      requestedByUserId: 'admin-id',
    );

    expect(result.failure, isA<InvalidCatalogItemParamsFailure>());
  });
}
