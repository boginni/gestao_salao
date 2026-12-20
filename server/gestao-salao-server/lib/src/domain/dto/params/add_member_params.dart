import '../entities/member_role_enum.dart';

class AddMemberParams {
  const AddMemberParams({
    required this.email,
    required this.role,
  });

  final String email;

  final MemberRoleEnum? role;
}
