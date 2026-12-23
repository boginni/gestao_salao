import '../../../domain/dto/params/client_params.dart';

class ClientParamsModel extends ClientParams {
  const ClientParamsModel({
    required super.name,
    required super.cpf,
    required super.email,
    required super.phone,
  });

  factory ClientParamsModel.fromParams(ClientParams params) {
    return ClientParamsModel(
      name: params.name,
      cpf: params.cpf,
      email: params.email,
      phone: params.phone,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'cpf': cpf, 'email': email, 'phone': phone};
  }
}
