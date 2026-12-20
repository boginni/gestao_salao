import '../../domain/dto/entities/workspace_entity.dart';

class WorkspaceJsonFormat {
  const WorkspaceJsonFormat();

  Map<String, dynamic> toJson(WorkspaceEntity workspace) {
    return {
      'id': workspace.id,
      'name': workspace.name,
      'address': workspace.address,
    };
  }
}
