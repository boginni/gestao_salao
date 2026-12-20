import '../../../domain/dto/params/add_member_params.dart';

class AddMemberParamsModel extends AddMemberParams {
  const AddMemberParamsModel({
    required super.email,
    required super.role,
  });

  factory AddMemberParamsModel.fromParams(AddMemberParams params) {
    return AddMemberParamsModel(email: params.email, role: params.role);
  }

  Map<String, dynamic> toJson() {
    return {'email': email, 'role': role.name};
  }
}
