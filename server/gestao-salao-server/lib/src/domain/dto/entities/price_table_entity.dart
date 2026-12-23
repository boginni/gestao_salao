class PriceTableEntity {
  const PriceTableEntity({
    required this.id,
    required this.name,
    required this.isDefault,
  });

  final String id;

  final String name;

  /// The table the catalog's price is read from and saved to.
  final bool isDefault;
}
