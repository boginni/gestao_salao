import 'package:gestao_salao/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/legal_entity_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao/src/domain/dto/params/legal_entity_params.dart';

const testAddress = AddressEntity(
  postalCode: '01310100',
  street: 'Avenida Paulista',
  number: '1000',
  complement: '',
  district: 'Bela Vista',
  city: 'São Paulo',
  state: 'SP',
);

/// Valid once normalized.
const testLegalEntityParams = LegalEntityParams(
  cnpj: '11222333000181',
  legalName: 'Salão Exemplo Ltda',
  tradeName: 'Salão Exemplo',
  municipalRegistration: '',
  municipalityCode: '3550308',
  taxRegime: TaxRegimeEnum.simplesNacional,
  address: testAddress,
);

const testLegalEntity = LegalEntityEntity(
  id: 'legal-entity-id',
  cnpj: '11222333000181',
  legalName: 'Salão Exemplo Ltda',
  tradeName: 'Salão Exemplo',
  municipalRegistration: '',
  municipalityCode: '3550308',
  taxRegime: TaxRegimeEnum.simplesNacional,
  address: testAddress,
);
