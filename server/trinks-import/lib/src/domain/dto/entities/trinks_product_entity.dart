class TrinksProductEntity {
  const TrinksProductEntity({
    required this.name,
    required this.description,
    required this.priceCents,
    required this.quantityInStock,
  });

  final String name;

  final String description;

  /// The selling price; 0 when Trinks has none.
  final int priceCents;

  /// Can be below 0, as in Trinks.
  final int quantityInStock;
}
