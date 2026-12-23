/// A list of prices for the catalog; every workspace has one default table.
class PriceTableEntity {
  const PriceTableEntity({
    required this.id,
    required this.name,
    required this.isDefault,
  });

  final String id;

  final String name;

  final bool isDefault;

  @override
  bool operator ==(Object other) =>
      other is PriceTableEntity &&
      other.id == id &&
      other.name == name &&
      other.isDefault == isDefault;

  @override
  int get hashCode => Object.hash(id, name, isDefault);
}
