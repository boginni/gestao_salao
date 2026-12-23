import '../entities/address_entity.dart';
import '../entities/tax_regime_enum.dart';

/// What registering or editing a legal entity sends.
class LegalEntityParams {
  const LegalEntityParams({
    required this.cnpj,
    required this.legalName,
    required this.tradeName,
    required this.municipalRegistration,
    required this.municipalityCode,
    required this.taxRegime,
    required this.address,
  });

  final String cnpj;

  final String legalName;

  final String tradeName;

  final String municipalRegistration;

  final String municipalityCode;

  /// Null when none was chosen, which is invalid.
  final TaxRegimeEnum? taxRegime;

  final AddressEntity address;

  @override
  bool operator ==(Object other) =>
      other is LegalEntityParams &&
      other.cnpj == cnpj &&
      other.legalName == legalName &&
      other.tradeName == tradeName &&
      other.municipalRegistration == municipalRegistration &&
      other.municipalityCode == municipalityCode &&
      other.taxRegime == taxRegime &&
      other.address == address;

  @override
  int get hashCode => Object.hash(
    cnpj,
    legalName,
    tradeName,
    municipalRegistration,
    municipalityCode,
    taxRegime,
    address,
  );
}
