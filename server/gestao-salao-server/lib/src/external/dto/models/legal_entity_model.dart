import '../../../domain/dto/entities/address_entity.dart';
import '../../../domain/dto/entities/legal_entity_entity.dart';
import '../../../domain/dto/entities/tax_regime_enum.dart';

class LegalEntityModel extends LegalEntityEntity {
  const LegalEntityModel({
    required super.id,
    required super.cnpj,
    required super.legalName,
    required super.tradeName,
    required super.municipalRegistration,
    required super.taxRegime,
    required super.address,
  });

  factory LegalEntityModel.fromColumns(Map<String, dynamic> columns) {
    return LegalEntityModel(
      id: columns['id'].toString(),
      cnpj: columns['cnpj'] as String,
      legalName: columns['legal_name'] as String,
      tradeName: columns['trade_name'] as String,
      municipalRegistration: columns['municipal_registration'] as String,
      taxRegime: TaxRegimeEnum.values.byName(columns['tax_regime'] as String),
      address: AddressEntity(
        postalCode: columns['postal_code'] as String,
        street: columns['street'] as String,
        number: columns['street_number'] as String,
        complement: columns['complement'] as String,
        district: columns['district'] as String,
        city: columns['city'] as String,
        state: columns['state'] as String,
      ),
    );
  }
}
