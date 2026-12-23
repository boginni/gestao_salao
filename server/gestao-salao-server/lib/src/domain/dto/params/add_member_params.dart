import '../entities/member_role_enum.dart';

class AddMemberParams {
  const AddMemberParams({
    required this.email,
    required this.role,
    this.name = '',
  });

  final String email;

  /// The name the workspace keeps for them; their email when left empty.
  final String name;

  final MemberRoleEnum? role;
}
