import '../../../domain/dto/entities/trinks_service_entity.dart';
import '../../../domain/logic/trinks_value_format.dart';

class TrinksServiceModel extends TrinksServiceEntity {
  const TrinksServiceModel({
    required super.name,
    required super.description,
    required super.priceCents,
  });

  factory TrinksServiceModel.fromJson(
    Map<String, dynamic> json, {
    TrinksValueFormat valueFormat = const TrinksValueFormat(),
  }) {
    return TrinksServiceModel(
      name: (json['nome'] as String? ?? '').trim(),
      description: (json['descricao'] as String? ?? '').trim(),
      priceCents: valueFormat.centsFromReais(json['preco'] as num?),
    );
  }
}
