class TrinksServiceEntity {
  const TrinksServiceEntity({
    required this.name,
    required this.description,
    required this.priceCents,
  });

  final String name;

  final String description;

  /// The price without promotions.
  final int priceCents;
}
