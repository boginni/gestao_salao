import '../../../domain/dto/entities/client_entity.dart';

class ClientModel extends ClientEntity {
  const ClientModel({
    required super.id,
    required super.name,
    required super.cpf,
    required super.email,
    required super.phone,
  });

  factory ClientModel.fromColumns(Map<String, dynamic> columns) {
    return ClientModel(
      id: columns['id'].toString(),
      name: columns['name'] as String,
      cpf: columns['cpf'] as String,
      email: columns['email'] as String,
      phone: columns['phone'] as String,
    );
  }

  Map<String, dynamic> toChangeData() {
    return {
      'personType': 'natural',
      'roles': ['client'],
      'name': name,
      'cpf': cpf,
      'contacts': {'email': email, 'phone': phone},
    };
  }
}
