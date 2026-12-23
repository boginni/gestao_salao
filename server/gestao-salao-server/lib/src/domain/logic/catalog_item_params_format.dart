import '../dto/params/catalog_item_params.dart';

/// Cleans what was typed and says whether it can be saved: a kind, a name, a
/// price of zero or more cents and a package content above 0.
class CatalogItemParamsFormat {
  const CatalogItemParamsFormat();

  CatalogItemParams normalize(CatalogItemParams params) {
    return CatalogItemParams(
      kind: params.kind,
      name: params.name.trim(),
      description: params.description.trim(),
      priceCents: params.priceCents,
      measure: params.measure,
      contentAmount: params.contentAmount,
    );
  }

  /// [params] must be normalized.
  bool isValid(CatalogItemParams params) {
    final priceCents = params.priceCents;
    final hasKind = params.kind != null;
    final hasName = params.name.isNotEmpty;
    final contentAmount = params.contentAmount;
    final hasValidPrice = priceCents != null && priceCents >= 0;
    final hasValidContent = contentAmount != null && contentAmount > 0;

    return hasKind && hasName && hasValidPrice && hasValidContent;
  }
}
