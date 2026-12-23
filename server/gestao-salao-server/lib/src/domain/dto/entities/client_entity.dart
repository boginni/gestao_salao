/// Someone the salon serves, shared by every location of the workspace.
class ClientEntity {
  const ClientEntity({
    required this.id,
    required this.name,
    required this.cpf,
    required this.email,
    required this.phone,
  });

  final String id;

  final String name;

  /// Eleven digits, or empty when the client didn't give one.
  final String cpf;

  final String email;

  final String phone;

  @override
  bool operator ==(Object other) =>
      other is ClientEntity &&
      other.id == id &&
      other.name == name &&
      other.cpf == cpf &&
      other.email == email &&
      other.phone == phone;

  @override
  int get hashCode => Object.hash(id, name, cpf, email, phone);
}
