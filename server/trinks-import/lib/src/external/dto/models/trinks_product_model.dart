import '../../../domain/dto/entities/trinks_product_entity.dart';
import '../../../domain/logic/trinks_value_format.dart';

class TrinksProductModel extends TrinksProductEntity {
  const TrinksProductModel({
    required super.name,
    required super.description,
    required super.priceCents,
    required super.quantityInStock,
  });

  factory TrinksProductModel.fromJson(
    Map<String, dynamic> json, {
    TrinksValueFormat valueFormat = const TrinksValueFormat(),
  }) {
    final stock = json['estoque'] as Map<String, dynamic>? ?? {};

    return TrinksProductModel(
      name: (json['nome'] as String? ?? '').trim(),
      description: (json['informacoesComplementares'] as String? ?? '').trim(),
      priceCents: valueFormat.centsFromReais(json['precoVenda'] as num?),
      quantityInStock: stock['atual'] as int? ?? 0,
    );
  }
}
