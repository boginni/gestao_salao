import 'member_role_enum.dart';

class MemberEntity {
  const MemberEntity({
    required this.userId,
    required this.email,
    required this.role,
  });

  final String userId;

  final String email;

  final MemberRoleEnum role;
}
