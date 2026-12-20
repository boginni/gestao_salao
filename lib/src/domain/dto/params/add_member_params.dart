import '../entities/member_role_enum.dart';

class AddMemberParams {
  const AddMemberParams({
    required this.email,
    required this.role,
  });

  final String email;

  final MemberRoleEnum role;

  @override
  bool operator ==(Object other) =>
      other is AddMemberParams && other.email == email && other.role == role;

  @override
  int get hashCode => Object.hash(email, role);
}
