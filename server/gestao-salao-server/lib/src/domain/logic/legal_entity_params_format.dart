import '../dto/params/legal_entity_params.dart';
import 'address_format.dart';
import 'cnpj_format.dart';

/// Cleans what was typed and says whether it can be saved. The municipality
/// code may be empty, or seven digits.
class LegalEntityParamsFormat {
  const LegalEntityParamsFormat({
    this.cnpjFormat = const CnpjFormat(),
    this.addressFormat = const AddressFormat(),
  });

  static final _municipalityCodeShape = RegExp(r'^[0-9]{7}$');
  static final _nonDigits = RegExp(r'\D');

  final CnpjFormat cnpjFormat;

  final AddressFormat addressFormat;

  LegalEntityParams normalize(LegalEntityParams params) {
    return LegalEntityParams(
      cnpj: cnpjFormat.normalize(params.cnpj),
      legalName: params.legalName.trim(),
      tradeName: params.tradeName.trim(),
      municipalRegistration: params.municipalRegistration.trim(),
      municipalityCode: params.municipalityCode.replaceAll(_nonDigits, ''),
      taxRegime: params.taxRegime,
      address: addressFormat.normalize(params.address),
    );
  }

  /// [params] must be normalized.
  bool isValid(LegalEntityParams params) {
    final hasValidCnpj = cnpjFormat.isValid(params.cnpj);
    final hasLegalName = params.legalName.isNotEmpty;
    final hasTaxRegime = params.taxRegime != null;
    final hasValidAddress = addressFormat.isValid(params.address);
    final municipalityCode = params.municipalityCode;
    final hasValidMunicipalityCode =
        municipalityCode.isEmpty ||
        _municipalityCodeShape.hasMatch(municipalityCode);
    final hasValidIdentification = hasValidCnpj && hasLegalName && hasTaxRegime;

    return hasValidIdentification &&
        hasValidAddress &&
        hasValidMunicipalityCode;
  }
}
