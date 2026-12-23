import '../../../domain/dto/params/legal_entity_params.dart';
import 'address_model.dart';

class LegalEntityParamsModel extends LegalEntityParams {
  const LegalEntityParamsModel({
    required super.cnpj,
    required super.legalName,
    required super.tradeName,
    required super.municipalRegistration,
    required super.municipalityCode,
    required super.taxRegime,
    required super.address,
  });

  factory LegalEntityParamsModel.fromParams(LegalEntityParams params) {
    return LegalEntityParamsModel(
      cnpj: params.cnpj,
      legalName: params.legalName,
      tradeName: params.tradeName,
      municipalRegistration: params.municipalRegistration,
      municipalityCode: params.municipalityCode,
      taxRegime: params.taxRegime,
      address: params.address,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cnpj': cnpj,
      'legalName': legalName,
      'tradeName': tradeName,
      'municipalRegistration': municipalRegistration,
      'municipalityCode': municipalityCode,
      'taxRegime': taxRegime?.name,
      'address': AddressModel.fromEntity(address).toJson(),
    };
  }
}
