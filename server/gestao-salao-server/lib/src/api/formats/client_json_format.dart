import '../../domain/dto/entities/client_entity.dart';

class ClientJsonFormat {
  const ClientJsonFormat();

  Map<String, dynamic> toJson(ClientEntity client) {
    return {
      'id': client.id,
      'name': client.name,
      'cpf': client.cpf,
      'email': client.email,
      'phone': client.phone,
    };
  }
}
