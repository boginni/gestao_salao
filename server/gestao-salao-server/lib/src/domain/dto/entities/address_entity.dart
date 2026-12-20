/// A Brazilian address, as tax documents ask for it.
class AddressEntity {
  const AddressEntity({
    required this.postalCode,
    required this.street,
    required this.number,
    required this.complement,
    required this.district,
    required this.city,
    required this.state,
  });

  /// The CEP, eight digits.
  final String postalCode;

  final String street;

  /// Text, as it may be `S/N`.
  final String number;

  final String complement;

  final String district;

  final String city;

  /// The UF, two capital letters.
  final String state;

  @override
  bool operator ==(Object other) =>
      other is AddressEntity &&
      other.postalCode == postalCode &&
      other.street == street &&
      other.number == number &&
      other.complement == complement &&
      other.district == district &&
      other.city == city &&
      other.state == state;

  @override
  int get hashCode => Object.hash(
    postalCode,
    street,
    number,
    complement,
    district,
    city,
    state,
  );
}
