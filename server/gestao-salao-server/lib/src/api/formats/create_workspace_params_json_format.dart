import '../../domain/dto/params/create_workspace_params.dart';

class CreateWorkspaceParamsJsonFormat {
  const CreateWorkspaceParamsJsonFormat();

  CreateWorkspaceParams fromJson(Map<String, dynamic> json) {
    return CreateWorkspaceParams(
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
    );
  }
}
