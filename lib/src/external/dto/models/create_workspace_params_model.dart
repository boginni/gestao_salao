import '../../../domain/dto/params/create_workspace_params.dart';

class CreateWorkspaceParamsModel extends CreateWorkspaceParams {
  const CreateWorkspaceParamsModel({
    required super.name,
    required super.address,
  });

  factory CreateWorkspaceParamsModel.fromParams(CreateWorkspaceParams params) {
    return CreateWorkspaceParamsModel(
      name: params.name,
      address: params.address,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'address': address};
  }
}
