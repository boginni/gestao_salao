import '../dto/entities/address_entity.dart';

/// Cleans a typed address and says whether it can be saved: a CEP of eight
/// digits, a two-letter UF and every field but the complement filled.
class AddressFormat {
  const AddressFormat();

  static final _nonDigits = RegExp(r'\D');
  static final _postalCodeShape = RegExp(r'^[0-9]{8}$');
  static final _stateShape = RegExp(r'^[A-Z]{2}$');

  AddressEntity normalize(AddressEntity address) {
    return AddressEntity(
      postalCode: address.postalCode.replaceAll(_nonDigits, ''),
      street: address.street.trim(),
      number: address.number.trim(),
      complement: address.complement.trim(),
      district: address.district.trim(),
      city: address.city.trim(),
      state: address.state.trim().toUpperCase(),
    );
  }

  /// [address] must be normalized.
  bool isValid(AddressEntity address) {
    final hasValidPostalCode = _postalCodeShape.hasMatch(address.postalCode);
    final hasValidState = _stateShape.hasMatch(address.state);
    final hasRequiredFields =
        address.street.isNotEmpty &&
        address.number.isNotEmpty &&
        address.district.isNotEmpty &&
        address.city.isNotEmpty;

    return hasValidPostalCode && hasValidState && hasRequiredFields;
  }
}
