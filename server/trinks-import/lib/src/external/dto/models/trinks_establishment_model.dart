import '../../../domain/dto/entities/trinks_establishment_entity.dart';

class TrinksEstablishmentModel extends TrinksEstablishmentEntity {
  const TrinksEstablishmentModel({
    required super.id,
    required super.name,
    required super.cnpj,
  });

  factory TrinksEstablishmentModel.fromJson(Map<String, dynamic> json) {
    return TrinksEstablishmentModel(
      id: '${json['id'] ?? ''}',
      name: json['nome'] as String? ?? '',
      cnpj: json['cnpj'] as String? ?? '',
    );
  }
}
