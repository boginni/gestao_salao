import '../../../domain/dto/params/update_workspace_params.dart';

class UpdateWorkspaceParamsModel extends UpdateWorkspaceParams {
  const UpdateWorkspaceParamsModel({
    required super.name,
    required super.address,
  });

  factory UpdateWorkspaceParamsModel.fromParams(UpdateWorkspaceParams params) {
    return UpdateWorkspaceParamsModel(
      name: params.name,
      address: params.address,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'address': address};
  }
}
