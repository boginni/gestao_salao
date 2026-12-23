/// What creating or editing a client sends.
class ClientParams {
  const ClientParams({
    required this.name,
    required this.cpf,
    required this.email,
    required this.phone,
  });

  final String name;

  final String cpf;

  final String email;

  final String phone;

  @override
  bool operator ==(Object other) =>
      other is ClientParams &&
      other.name == name &&
      other.cpf == cpf &&
      other.email == email &&
      other.phone == phone;

  @override
  int get hashCode => Object.hash(name, cpf, email, phone);
}
