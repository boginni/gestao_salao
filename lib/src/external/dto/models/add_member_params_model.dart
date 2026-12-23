import '../../../domain/dto/params/add_member_params.dart';

class AddMemberParamsModel extends AddMemberParams {
  const AddMemberParamsModel({
    required super.email,
    required super.role,
    super.name,
  });

  factory AddMemberParamsModel.fromParams(AddMemberParams params) {
    return AddMemberParamsModel(
      email: params.email,
      role: params.role,
      name: params.name,
    );
  }

  Map<String, dynamic> toJson() {
    return {'email': email, 'name': name, 'role': role.name};
  }
}
