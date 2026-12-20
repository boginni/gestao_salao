import '../../domain/dto/params/update_workspace_params.dart';

class UpdateWorkspaceParamsJsonFormat {
  const UpdateWorkspaceParamsJsonFormat();

  UpdateWorkspaceParams fromJson(Map<String, dynamic> json) {
    return UpdateWorkspaceParams(
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
    );
  }
}
