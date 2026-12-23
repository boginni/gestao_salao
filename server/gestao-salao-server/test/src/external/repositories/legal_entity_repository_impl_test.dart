import 'package:gestao_salao_server/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/legal_entity_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/params/legal_entity_params.dart';
import 'package:gestao_salao_server/src/domain/failures/invalid_legal_entity_params_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/legal_entity_already_exists_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/legal_entity_not_found_failure.dart';
import 'package:gestao_salao_server/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_legal_entity_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/repositories/legal_entity_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockPostgresLegalEntityDatasource extends Mock
    implements PostgresLegalEntityDatasource {}

class MockPostgresMemberDatasource extends Mock
    implements PostgresMemberDatasource {}

void main() {
  const workspaceId = 'workspace-id';

  const typedParams = LegalEntityParams(
    cnpj: '12.abc.345/01de-35',
    legalName: '  Salão Bela Ltda ',
    tradeName: '',
    municipalRegistration: '',
    municipalityCode: '3550308',
    taxRegime: TaxRegimeEnum.simplesNacional,
    address: AddressEntity(
      postalCode: '01310-100',
      street: 'Avenida Paulista',
      number: '1000',
      complement: '',
      district: 'Bela Vista',
      city: 'São Paulo',
      state: 'sp',
    ),
  );

  const savedParams = LegalEntityParams(
    cnpj: '12ABC34501DE35',
    legalName: 'Salão Bela Ltda',
    tradeName: '',
    municipalRegistration: '',
    municipalityCode: '3550308',
    taxRegime: TaxRegimeEnum.simplesNacional,
    address: AddressEntity(
      postalCode: '01310100',
      street: 'Avenida Paulista',
      number: '1000',
      complement: '',
      district: 'Bela Vista',
      city: 'São Paulo',
      state: 'SP',
    ),
  );

  const savedLegalEntity = LegalEntityEntity(
    id: 'legal-entity-id',
    cnpj: '12ABC34501DE35',
    legalName: 'Salão Bela Ltda',
    tradeName: '',
    municipalRegistration: '',
    municipalityCode: '3550308',
    taxRegime: TaxRegimeEnum.simplesNacional,
    address: AddressEntity(
      postalCode: '01310100',
      street: 'Avenida Paulista',
      number: '1000',
      complement: '',
      district: 'Bela Vista',
      city: 'São Paulo',
      state: 'SP',
    ),
  );

  late MockPostgresLegalEntityDatasource datasource;
  late MockPostgresMemberDatasource memberDatasource;
  late LegalEntityRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(savedParams);
  });

  setUp(() {
    datasource = MockPostgresLegalEntityDatasource();
    memberDatasource = MockPostgresMemberDatasource();
    repository = LegalEntityRepositoryImpl(datasource, memberDatasource);

    when(
      () => memberDatasource.canManageMembers(workspaceId, userId: 'admin-id'),
    ).thenAnswer((_) async => true);
    when(
      () => memberDatasource.canManageMembers(workspaceId, userId: 'worker-id'),
    ).thenAnswer((_) async => false);
  });

  test('given an admin and a typed CNPJ with punctuation '
      'when they register it '
      'then it is saved cleaned up', () async {
    when(
      () => datasource.isCnpjTaken(workspaceId, '12ABC34501DE35'),
    ).thenAnswer((_) async => false);
    when(
      () => datasource.insert(
        workspaceId,
        savedParams,
        changedByUserId: 'admin-id',
      ),
    ).thenAnswer((_) async => savedLegalEntity);

    final result = await repository.create(
      workspaceId,
      typedParams,
      requestedByUserId: 'admin-id',
    );

    expect(result.success, savedLegalEntity);
  });

  test('given a wrong check digit or no tax regime '
      'when it is registered '
      'then it is refused before reaching the database', () async {
    const wrongCnpjParams = LegalEntityParams(
      cnpj: '12ABC34501DE36',
      legalName: 'Salão Bela Ltda',
      tradeName: '',
      municipalRegistration: '',
      municipalityCode: '3550308',
      taxRegime: TaxRegimeEnum.mei,
      address: AddressEntity(
        postalCode: '01310100',
        street: 'Avenida Paulista',
        number: '1000',
        complement: '',
        district: 'Bela Vista',
        city: 'São Paulo',
        state: 'SP',
      ),
    );
    const noTaxRegimeParams = LegalEntityParams(
      cnpj: '12ABC34501DE35',
      legalName: 'Salão Bela Ltda',
      tradeName: '',
      municipalRegistration: '',
      municipalityCode: '3550308',
      taxRegime: null,
      address: AddressEntity(
        postalCode: '01310100',
        street: 'Avenida Paulista',
        number: '1000',
        complement: '',
        district: 'Bela Vista',
        city: 'São Paulo',
        state: 'SP',
      ),
    );

    for (final params in [wrongCnpjParams, noTaxRegimeParams]) {
      final result = await repository.create(
        workspaceId,
        params,
        requestedByUserId: 'admin-id',
      );

      expect(result.failure, isA<InvalidLegalEntityParamsFailure>());
    }

    verifyNever(
      () => datasource.insert(
        any(),
        any(),
        changedByUserId: any(named: 'changedByUserId'),
      ),
    );
  });

  test('given a worker '
      'when they list or register legal entities '
      'then access is denied', () async {
    final listResult = await repository.findByWorkspace(
      workspaceId,
      requestedByUserId: 'worker-id',
    );
    final createResult = await repository.create(
      workspaceId,
      typedParams,
      requestedByUserId: 'worker-id',
    );

    expect(listResult.failure, isA<WorkspaceAccessDeniedFailure>());
    expect(createResult.failure, isA<WorkspaceAccessDeniedFailure>());
  });

  test('given a CNPJ the workspace already has '
      'when it is registered again '
      'then it is refused as existing', () async {
    when(
      () => datasource.isCnpjTaken(workspaceId, '12ABC34501DE35'),
    ).thenAnswer((_) async => true);

    final result = await repository.create(
      workspaceId,
      typedParams,
      requestedByUserId: 'admin-id',
    );

    expect(result.failure, isA<LegalEntityAlreadyExistsFailure>());
    verifyNever(
      () => datasource.insert(
        any(),
        any(),
        changedByUserId: any(named: 'changedByUserId'),
      ),
    );
  });

  test('given an edit keeping its own CNPJ '
      'when it is saved '
      'then only other legal entities count as taken', () async {
    when(
      () => datasource.exists(workspaceId, 'legal-entity-id'),
    ).thenAnswer((_) async => true);
    when(
      () => datasource.isCnpjTaken(
        workspaceId,
        '12ABC34501DE35',
        exceptLegalEntityId: 'legal-entity-id',
      ),
    ).thenAnswer((_) async => false);
    when(
      () => datasource.update(
        workspaceId,
        'legal-entity-id',
        savedParams,
        changedByUserId: 'admin-id',
      ),
    ).thenAnswer((_) async => savedLegalEntity);

    final result = await repository.update(
      workspaceId,
      'legal-entity-id',
      typedParams,
      requestedByUserId: 'admin-id',
    );

    expect(result.success, savedLegalEntity);
  });

  test('given a legal entity of another workspace '
      'when it is edited '
      'then it is not found', () async {
    when(
      () => datasource.exists(workspaceId, 'other-id'),
    ).thenAnswer((_) async => false);

    final result = await repository.update(
      workspaceId,
      'other-id',
      typedParams,
      requestedByUserId: 'admin-id',
    );

    expect(result.failure, isA<LegalEntityNotFoundFailure>());
  });
}
