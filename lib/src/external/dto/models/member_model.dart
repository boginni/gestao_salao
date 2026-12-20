import '../../../domain/dto/entities/member_entity.dart';
import '../../../domain/dto/entities/member_role_enum.dart';

class MemberModel extends MemberEntity {
  const MemberModel({
    required super.userId,
    required super.email,
    required super.role,
  });

  /// An unknown role reads as `worker`, the one with the least access.
  factory MemberModel.fromJson(Map<String, dynamic> json) {
    return MemberModel(
      userId: json['userId'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role:
          MemberRoleEnum.values.asNameMap()[json['role']] ??
          MemberRoleEnum.worker,
    );
  }

  factory MemberModel.fromEntity(MemberEntity member) {
    return MemberModel(
      userId: member.userId,
      email: member.email,
      role: member.role,
    );
  }

  Map<String, dynamic> toJson() {
    return {'userId': userId, 'email': email, 'role': role.name};
  }
}
