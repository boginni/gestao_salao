import '../../domain/dto/entities/address_entity.dart';
import '../../domain/dto/entities/tax_regime_enum.dart';
import '../../domain/dto/params/legal_entity_params.dart';

/// Missing or mistyped fields become empty, for the repository to refuse.
class LegalEntityParamsJsonFormat {
  const LegalEntityParamsJsonFormat();

  LegalEntityParams fromJson(Map<String, dynamic> json) {
    final addressJson = json['address'];
    final address = addressJson is Map<String, dynamic>
        ? addressJson
        : const <String, dynamic>{};

    return LegalEntityParams(
      cnpj: textOf(json['cnpj']),
      legalName: textOf(json['legalName']),
      tradeName: textOf(json['tradeName']),
      municipalRegistration: textOf(json['municipalRegistration']),
      municipalityCode: textOf(json['municipalityCode']),
      taxRegime: TaxRegimeEnum.values.asNameMap()[json['taxRegime']],
      address: AddressEntity(
        postalCode: textOf(address['postalCode']),
        street: textOf(address['street']),
        number: textOf(address['number']),
        complement: textOf(address['complement']),
        district: textOf(address['district']),
        city: textOf(address['city']),
        state: textOf(address['state']),
      ),
    );
  }

  String textOf(Object? jsonValue) => jsonValue is String ? jsonValue : '';
}
