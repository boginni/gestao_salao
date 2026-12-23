import '../../domain/dto/entities/member_role_enum.dart';
import '../../domain/dto/params/add_member_params.dart';

class AddMemberParamsJsonFormat {
  const AddMemberParamsJsonFormat();

  AddMemberParams fromJson(Map<String, dynamic> json) {
    return AddMemberParams(
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      role: MemberRoleEnum.values.asNameMap()[json['role']],
    );
  }
}
