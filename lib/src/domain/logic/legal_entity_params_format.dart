import '../dto/entities/address_entity.dart';
import '../dto/params/legal_entity_params.dart';
import 'cnpj_format.dart';

/// Cleans what was typed and says whether it can be saved. The municipality
/// code may be empty, or seven digits.
class LegalEntityParamsFormat {
  const LegalEntityParamsFormat({this.cnpjFormat = const CnpjFormat()});

  final CnpjFormat cnpjFormat;

  static final _nonDigits = RegExp(r'\D');
  static final _postalCodeShape = RegExp(r'^[0-9]{8}$');
  static final _stateShape = RegExp(r'^[A-Z]{2}$');
  static final _municipalityCodeShape = RegExp(r'^[0-9]{7}$');

  LegalEntityParams normalize(LegalEntityParams params) {
    final address = params.address;

    return LegalEntityParams(
      cnpj: cnpjFormat.normalize(params.cnpj),
      legalName: params.legalName.trim(),
      tradeName: params.tradeName.trim(),
      municipalRegistration: params.municipalRegistration.trim(),
      municipalityCode: params.municipalityCode.replaceAll(_nonDigits, ''),
      taxRegime: params.taxRegime,
      address: AddressEntity(
        postalCode: address.postalCode.replaceAll(_nonDigits, ''),
        street: address.street.trim(),
        number: address.number.trim(),
        complement: address.complement.trim(),
        district: address.district.trim(),
        city: address.city.trim(),
        state: address.state.trim().toUpperCase(),
      ),
    );
  }

  /// [params] must be normalized.
  bool isValid(LegalEntityParams params) {
    final address = params.address;
    final hasValidCnpj = cnpjFormat.isValid(params.cnpj);
    final hasLegalName = params.legalName.isNotEmpty;
    final hasTaxRegime = params.taxRegime != null;
    final hasValidPostalCode = _postalCodeShape.hasMatch(address.postalCode);
    final hasValidState = _stateShape.hasMatch(address.state);
    final hasRequiredAddressFields =
        address.street.isNotEmpty &&
        address.number.isNotEmpty &&
        address.district.isNotEmpty &&
        address.city.isNotEmpty;

    final municipalityCode = params.municipalityCode;
    final hasValidMunicipalityCode =
        municipalityCode.isEmpty ||
        _municipalityCodeShape.hasMatch(municipalityCode);

    return hasValidCnpj &&
        hasLegalName &&
        hasTaxRegime &&
        hasValidPostalCode &&
        hasValidState &&
        hasRequiredAddressFields &&
        hasValidMunicipalityCode;
  }
}
