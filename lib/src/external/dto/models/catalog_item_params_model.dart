import '../../../domain/dto/params/catalog_item_params.dart';

class CatalogItemParamsModel extends CatalogItemParams {
  const CatalogItemParamsModel({
    required super.kind,
    required super.name,
    required super.description,
    required super.priceCents,
    super.measure,
    super.contentAmount,
  });

  factory CatalogItemParamsModel.fromParams(CatalogItemParams params) {
    return CatalogItemParamsModel(
      kind: params.kind,
      name: params.name,
      description: params.description,
      priceCents: params.priceCents,
      measure: params.measure,
      contentAmount: params.contentAmount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kind': kind?.name,
      'name': name,
      'description': description,
      'priceCents': priceCents,
      'measure': measure.name,
      'contentAmount': contentAmount,
    };
  }
}
