import '../entities/member_role_enum.dart';

class AddMemberParams {
  const AddMemberParams({
    required this.email,
    required this.role,
    this.name = '',
  });

  final String email;

  /// The name the workspace keeps for them; the server uses their email when
  /// it is empty.
  final String name;

  final MemberRoleEnum role;

  @override
  bool operator ==(Object other) =>
      other is AddMemberParams &&
      other.email == email &&
      other.name == name &&
      other.role == role;

  @override
  int get hashCode => Object.hash(email, name, role);
}
