class TrinksClientEntity {
  const TrinksClientEntity({
    required this.name,
    required this.cpf,
    required this.email,
    required this.phone,
  });

  final String name;

  /// Digits only, as Trinks keeps it: it may be empty or invalid.
  final String cpf;

  final String email;

  /// DDD and number, digits only; the first phone Trinks has.
  final String phone;
}
