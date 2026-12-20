/// A made-up Brazilian address, with a real city, state and CEP.
class RandomAddressRecord {
  const RandomAddressRecord({
    required this.postalCode,
    required this.street,
    required this.number,
    required this.complement,
    required this.district,
    required this.city,
    required this.state,
  });

  /// Eight digits, no dash.
  final String postalCode;

  final String street;

  final String number;

  final String complement;

  final String district;

  final String city;

  final String state;

  /// `Avenida Paulista, 1000 - Bela Vista, São Paulo - SP`, for one-line
  /// address fields.
  String toLine() {
    return '$street, $number - $district, $city - $state';
  }
}
