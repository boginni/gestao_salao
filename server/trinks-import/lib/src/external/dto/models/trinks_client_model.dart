import '../../../domain/dto/entities/trinks_client_entity.dart';
import '../../../domain/logic/trinks_value_format.dart';

class TrinksClientModel extends TrinksClientEntity {
  const TrinksClientModel({
    required super.name,
    required super.cpf,
    required super.email,
    required super.phone,
  });

  /// An item of `GET /v1/clientes` asked with `IncluirDetalhes=true`, the
  /// only way it has the CPF.
  factory TrinksClientModel.fromJson(
    Map<String, dynamic> json, {
    TrinksValueFormat valueFormat = const TrinksValueFormat(),
  }) {
    final details = json['clienteDetalhes'] as Map<String, dynamic>? ?? {};

    return TrinksClientModel(
      name: (json['nome'] as String? ?? '').trim(),
      cpf: valueFormat.digitsOf(details['cpf'] as String?),
      email: (json['email'] as String? ?? '').trim(),
      phone: valueFormat.firstPhoneOf(json['telefones'] as List<dynamic>?),
    );
  }
}
