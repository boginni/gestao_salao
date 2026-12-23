import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao/src/domain/dto/params/legal_entity_params.dart';
import 'package:gestao_salao/src/domain/failures/invalid_legal_entity_params_failure.dart';
import 'package:gestao_salao/src/domain/failures/legal_entity_not_found_failure.dart';
import 'package:gestao_salao/src/external/datasources/legal_entity_datasource.dart';
import 'package:gestao_salao/src/external/repositories/legal_entity_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../legal_entity_testing.dart';

class MockLegalEntityDatasource extends Mock implements LegalEntityDatasource {}

void main() {
  late MockLegalEntityDatasource datasource;
  late LegalEntityRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(testLegalEntityParams);
  });

  setUp(() {
    datasource = MockLegalEntityDatasource();
    repository = LegalEntityRepositoryImpl(datasource);
  });

  test('given typed values with punctuation and spaces '
      'when a legal entity is created '
      'then the datasource gets them clean', () async {
    when(
      () => datasource.create('workspace-id', any()),
    ).thenAnswer((_) async => testLegalEntity);

    final result = await repository.create(
      'workspace-id',
      const LegalEntityParams(
        cnpj: ' 11.222.333/0001-81 ',
        legalName: ' Salão Exemplo Ltda ',
        tradeName: 'Salão Exemplo',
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
      ),
    );

    expect(result.isSuccess, isTrue);
    verify(
      () => datasource.create('workspace-id', testLegalEntityParams),
    ).called(1);
  });

  test('given a CNPJ with wrong check digits '
      'when a legal entity is created '
      'then it fails without calling the datasource', () async {
    const params = LegalEntityParams(
      cnpj: '11222333000182',
      legalName: 'Salão Exemplo Ltda',
      tradeName: '',
      municipalRegistration: '',
      municipalityCode: '3550308',
      taxRegime: null,
      address: testAddress,
    );

    final result = await repository.create('workspace-id', params);

    expect(result.failure, isA<InvalidLegalEntityParamsFailure>());
    verifyZeroInteractions(datasource);
  });

  test('given the workspace has no legal entity with that id '
      'when it is found by id '
      'then it fails with not found', () async {
    when(
      () => datasource.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => [testLegalEntity]);

    final result = await repository.findById('workspace-id', 'missing-id');

    expect(result.failure, isA<LegalEntityNotFoundFailure>());
  });
}
