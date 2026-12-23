import '../../../domain/dto/entities/legal_entity_entity.dart';
import '../../../domain/dto/entities/tax_regime_enum.dart';
import 'address_model.dart';

class LegalEntityModel extends LegalEntityEntity {
  const LegalEntityModel({
    required super.id,
    required super.cnpj,
    required super.legalName,
    required super.tradeName,
    required super.municipalRegistration,
    required super.municipalityCode,
    required super.taxRegime,
    required super.address,
  });

  /// The server only saves known tax regimes, so an unknown one means this
  /// app is older than the server: it reads as `simplesNacional`, the most
  /// common among salons.
  factory LegalEntityModel.fromJson(Map<String, dynamic> json) {
    return LegalEntityModel(
      id: json['id'] as String? ?? '',
      cnpj: json['cnpj'] as String? ?? '',
      legalName: json['legalName'] as String? ?? '',
      tradeName: json['tradeName'] as String? ?? '',
      municipalRegistration: json['municipalRegistration'] as String? ?? '',
      municipalityCode: json['municipalityCode'] as String? ?? '',
      taxRegime:
          TaxRegimeEnum.values.asNameMap()[json['taxRegime']] ??
          TaxRegimeEnum.simplesNacional,
      address: AddressModel.fromJson(
        json['address'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  factory LegalEntityModel.fromEntity(LegalEntityEntity legalEntity) {
    return LegalEntityModel(
      id: legalEntity.id,
      cnpj: legalEntity.cnpj,
      legalName: legalEntity.legalName,
      tradeName: legalEntity.tradeName,
      municipalRegistration: legalEntity.municipalRegistration,
      municipalityCode: legalEntity.municipalityCode,
      taxRegime: legalEntity.taxRegime,
      address: legalEntity.address,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cnpj': cnpj,
      'legalName': legalName,
      'tradeName': tradeName,
      'municipalRegistration': municipalRegistration,
      'municipalityCode': municipalityCode,
      'taxRegime': taxRegime.name,
      'address': AddressModel.fromEntity(address).toJson(),
    };
  }
}
