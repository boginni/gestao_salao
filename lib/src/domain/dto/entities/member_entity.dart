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

  @override
  bool operator ==(Object other) =>
      other is MemberEntity &&
      other.userId == userId &&
      other.email == email &&
      other.role == role;

  @override
  int get hashCode => Object.hash(userId, email, role);
}
