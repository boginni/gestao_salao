import '../dto/params/legal_entity_params.dart';
import 'address_format.dart';
import 'cnpj_format.dart';

/// Cleans what was typed and says whether it can be saved.
class LegalEntityParamsFormat {
  const LegalEntityParamsFormat({
    this.cnpjFormat = const CnpjFormat(),
    this.addressFormat = const AddressFormat(),
  });

  final CnpjFormat cnpjFormat;

  final AddressFormat addressFormat;

  LegalEntityParams normalize(LegalEntityParams params) {
    return LegalEntityParams(
      cnpj: cnpjFormat.normalize(params.cnpj),
      legalName: params.legalName.trim(),
      tradeName: params.tradeName.trim(),
      municipalRegistration: params.municipalRegistration.trim(),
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

    return hasValidCnpj && hasLegalName && hasTaxRegime && hasValidAddress;
  }
}
