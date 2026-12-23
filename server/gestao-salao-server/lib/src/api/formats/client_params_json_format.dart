import '../../domain/dto/params/client_params.dart';

/// Missing or mistyped fields become empty, for the repository to refuse.
class ClientParamsJsonFormat {
  const ClientParamsJsonFormat();

  ClientParams fromJson(Map<String, dynamic> json) {
    return ClientParams(
      name: textOf(json['name']),
      cpf: textOf(json['cpf']),
      email: textOf(json['email']),
      phone: textOf(json['phone']),
    );
  }

  String textOf(Object? jsonValue) => jsonValue is String ? jsonValue : '';
}
