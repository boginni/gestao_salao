/// A catalog item's price in one price table.
class ItemPriceEntity {
  const ItemPriceEntity({
    required this.catalogItemId,
    required this.priceCents,
  });

  final String catalogItemId;

  final int priceCents;
}
