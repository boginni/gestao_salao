import 'package:gestao_salao_server/src/domain/dto/entities/client_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/params/client_params.dart';
import 'package:gestao_salao_server/src/domain/failures/client_not_found_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_client_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_client_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/client_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresClientDatasource extends Mock
    implements PostgresClientDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

void main() {
  const workspaceId = 'workspace-id';
  const savedParams = ClientParams(
    name: 'Ana Souza',
    cpf: '52998224725',
    email: 'ana@example.com',
    phone: '',
  );
  const savedClient = ClientEntity(
    id: 'client-id',
    name: 'Ana Souza',
    cpf: '52998224725',
    email: 'ana@example.com',
    phone: '',
  );

  late MockPostgresClientDatasource datasource;
  late MockPostgresMemberDatasource members;
  late ClientRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(savedParams);
  });

  setUp(() {
    datasource = MockPostgresClientDatasource();
    members = MockPostgresMemberDatasource();
    repository = ClientRepositoryImpl(datasource, members);
    when(
      () => members.findRole(workspaceId, 'user-id'),
    ).thenAnswer((_) async => MemberRoleEnum.worker);
  });

  test('given a worker types a formatted CPF and email '
      'when they create a client '
      'then it is saved clean', () async {
    when(
      () => datasource.insert(
        workspaceId,
        savedParams,
        changedByUserId: 'user-id',
      ),
    ).thenAnswer((_) async => savedClient);

    final result = await repository.create(
      workspaceId,
      const ClientParams(
        name: ' Ana Souza ',
        cpf: '529.982.247-25',
        email: 'Ana@Example.com ',
        phone: '',
      ),
      requestedByUserId: 'user-id',
    );

    expect(result.success, savedClient);
  });

  test('given a CPF with wrong check digits '
      'when a client is created '
      'then it is refused before saving', () async {
    final result = await repository.create(
      workspaceId,
      const ClientParams(
        name: 'Ana',
        cpf: '529.982.247-26',
        email: '',
        phone: '',
      ),
      requestedByUserId: 'user-id',
    );

    expect(result.failure, isA<InvalidClientParamsFailure>());
    verifyNever(
      () => datasource.insert(
        any(),
        any(),
        changedByUserId: any(named: 'changedByUserId'),
      ),
    );
  });

  test('given someone outside the workspace '
      'when they list its clients '
      'then they are denied', () async {
    when(
      () => members.findRole(workspaceId, 'outsider-id'),
    ).thenAnswer((_) async => null);

    final result = await repository.findByWorkspace(
      workspaceId,
      requestedByUserId: 'outsider-id',
    );

    expect(result.failure, isA<WorkspaceAccessDeniedFailure>());
  });

  test('given the client is not in the workspace '
      'when it is deleted '
      'then it is not found', () async {
    when(
      () => datasource.delete(
        workspaceId,
        'missing-id',
        changedByUserId: 'user-id',
      ),
    ).thenAnswer((_) async => false);

    final result = await repository.delete(
      workspaceId,
      'missing-id',
      requestedByUserId: 'user-id',
    );

    expect(result.failure, isA<ClientNotFoundFailure>());
  });
}
