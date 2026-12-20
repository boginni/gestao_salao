import '../../domain/dto/entities/member_entity.dart';

class MemberJsonFormat {
  const MemberJsonFormat();

  Map<String, dynamic> toJson(MemberEntity member) {
    return {
      'userId': member.userId,
      'email': member.email,
      'role': member.role.name,
    };
  }
}
