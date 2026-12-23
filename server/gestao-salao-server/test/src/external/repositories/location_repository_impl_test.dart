import 'package:gestao_salao_server/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/location_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/params/location_params.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_location_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/location_not_found_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_legal_entity_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_location_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/location_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresLocationDatasource extends Mock
    implements PostgresLocationDatasource {}

class MockPostgresLegalEntityDatasource extends Mock
    implements PostgresLegalEntityDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

void main() {
  const workspaceId = 'workspace-id';

  const typedParams = LocationParams(
    name: '  Paulista ',
    address: AddressEntity(
      postalCode: '01310-100',
      street: 'Avenida Paulista',
      number: '1000',
      complement: '',
      district: 'Bela Vista',
      city: 'São Paulo',
      state: 'sp',
    ),
    defaultLegalEntityId: ' ',
  );

  const savedParams = LocationParams(
    name: 'Paulista',
    address: AddressEntity(
      postalCode: '01310100',
      street: 'Avenida Paulista',
      number: '1000',
      complement: '',
      district: 'Bela Vista',
      city: 'São Paulo',
      state: 'SP',
    ),
    defaultLegalEntityId: null,
  );

  const savedLocation = LocationEntity(
    id: 'location-id',
    name: 'Paulista',
    address: AddressEntity(
      postalCode: '01310100',
      street: 'Avenida Paulista',
      number: '1000',
      complement: '',
      district: 'Bela Vista',
      city: 'São Paulo',
      state: 'SP',
    ),
    defaultLegalEntityId: null,
  );

  late MockPostgresLocationDatasource datasource;
  late MockPostgresLegalEntityDatasource legalEntities;
  late MockPostgresMemberDatasource members;
  late LocationRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(savedParams);
  });

  setUp(() {
    datasource = MockPostgresLocationDatasource();
    legalEntities = MockPostgresLegalEntityDatasource();
    members = MockPostgresMemberDatasource();
    repository = LocationRepositoryImpl(datasource, legalEntities, members);
  });

  void answerCanManage(bool canManage) {
    when(
      () => members.canManageMembers(workspaceId, userId: 'user-id'),
    ).thenAnswer((_) async => canManage);
  }

  test('given a worker of the workspace '
      'when its locations are listed '
      'then they see them', () async {
    when(
      () => members.findRole(workspaceId, 'user-id'),
    ).thenAnswer((_) async => MemberRoleEnum.worker);
    when(
      () => datasource.findByWorkspace(workspaceId),
    ).thenAnswer((_) async => [savedLocation]);

    final result = await repository.findByWorkspace(
      workspaceId,
      requestedByUserId: 'user-id',
    );

    expect(result.success, [savedLocation]);
  });

  test('given someone who is not a member '
      'when the locations are listed '
      'then they are denied', () async {
    when(
      () => members.findRole(workspaceId, 'user-id'),
    ).thenAnswer((_) async => null);

    final result = await repository.findByWorkspace(
      workspaceId,
      requestedByUserId: 'user-id',
    );

    expect(result.failure, isA<WorkspaceAccessDeniedFailure>());
    verifyNever(() => datasource.findByWorkspace(any()));
  });

  test('given typed values and a blank default PJ '
      'when a location is created '
      'then it is saved clean, without a default PJ', () async {
    answerCanManage(true);
    when(
      () => datasource.insert(
        workspaceId,
        savedParams,
        changedByUserId: any(named: 'changedByUserId'),
      ),
    ).thenAnswer((_) async => savedLocation);

    final result = await repository.create(
      workspaceId,
      typedParams,
      requestedByUserId: 'user-id',
    );

    expect(result.success, savedLocation);
  });

  test('given a worker '
      'when they create a location '
      'then they are denied before anything is saved', () async {
    answerCanManage(false);

    final result = await repository.create(
      workspaceId,
      typedParams,
      requestedByUserId: 'user-id',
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

  test('given a default PJ of another workspace '
      'when a location is created '
      'then it is refused as invalid', () async {
    answerCanManage(true);
    when(
      () => legalEntities.exists(workspaceId, 'other-pj'),
    ).thenAnswer((_) async => false);

    final result = await repository.create(
      workspaceId,
      const LocationParams(
        name: 'Paulista',
        address: AddressEntity(
          postalCode: '01310100',
          street: 'Avenida Paulista',
          number: '1000',
          complement: '',
          district: 'Bela Vista',
          city: 'São Paulo',
          state: 'SP',
        ),
        defaultLegalEntityId: 'other-pj',
      ),
      requestedByUserId: 'user-id',
    );

    expect(result.failure, isA<InvalidLocationParamsFailure>());
    verifyNever(
      () => datasource.insert(
        any(),
        any(),
        changedByUserId: any(named: 'changedByUserId'),
      ),
    );
  });

  test('given a location that is not in the workspace '
      'when it is updated '
      'then it is not found', () async {
    answerCanManage(true);
    when(
      () => datasource.exists(workspaceId, 'missing-id'),
    ).thenAnswer((_) async => false);

    final result = await repository.update(
      workspaceId,
      'missing-id',
      typedParams,
      requestedByUserId: 'user-id',
    );

    expect(result.failure, isA<LocationNotFoundFailure>());
  });
}
