import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/params/session_item_params.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_session_params_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_session_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/session_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresSessionDatasource extends Mock
    implements PostgresSessionDatasource {}

class MockPostgresCatalogItemDatasource extends Mock
    implements PostgresCatalogItemDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

void main() {
  const workspaceId = 'workspace-id';
  late MockPostgresSessionDatasource datasource;
  late MockPostgresCatalogItemDatasource catalogItems;
  late SessionRepositoryImpl repository;

  setUp(() {
    datasource = MockPostgresSessionDatasource();
    catalogItems = MockPostgresCatalogItemDatasource();
    final members = MockPostgresMemberDatasource();
    repository = SessionRepositoryImpl(datasource, catalogItems, members);
    when(
      () => members.findRole(workspaceId, 'worker-id'),
    ).thenAnswer((_) async => MemberRoleEnum.worker);
  });

  test('given free text '
      'when it is taken from stock '
      'then it fails before saving', () async {
    final result = await repository.addItem(
      workspaceId,
      'session-id',
      const SessionItemParams(
        catalogItemId: '',
        name: 'Toner da cliente',
        quantityUsed: 20,
        isTakenFromStock: true,
        observations: '',
      ),
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<InvalidSessionParamsFailure>());
  });

  test('given a service '
      'when it is taken from stock '
      'then it fails before saving', () async {
    when(() => catalogItems.findById(workspaceId, 'haircut-id')).thenAnswer(
      (_) async => const CatalogItemEntity(
        id: 'haircut-id',
        kind: CatalogItemKindEnum.service,
        name: 'Corte',
        description: '',
        priceCents: 8000,
      ),
    );

    final result = await repository.addItem(
      workspaceId,
      'session-id',
      const SessionItemParams(
        catalogItemId: 'haircut-id',
        name: '',
        quantityUsed: 1,
        isTakenFromStock: true,
        observations: '',
      ),
      requestedByUserId: 'worker-id',
    );

    expect(result.failure, isA<InvalidSessionParamsFailure>());
    verifyZeroInteractions(datasource);
  });
}
