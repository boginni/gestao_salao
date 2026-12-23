import '../../../domain/dto/entities/member_entity.dart';
import '../../../domain/dto/entities/member_role_enum.dart';

class MemberModel extends MemberEntity {
  const MemberModel({
    required super.userId,
    required super.email,
    required super.role,
  });

  factory MemberModel.fromColumns(Map<String, dynamic> columns) {
    return MemberModel(
      userId: columns['user_id'].toString(),
      email: columns['email'] as String,
      role: MemberRoleEnum.values.byName(columns['role'] as String),
    );
  }

  Map<String, dynamic> toChangeData() {
    return {'userId': userId, 'email': email, 'role': role.name};
  }
}
