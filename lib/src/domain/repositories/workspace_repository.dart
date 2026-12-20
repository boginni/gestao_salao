import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/workspace_entity.dart';
import '../dto/params/create_workspace_params.dart';
import '../dto/params/update_workspace_params.dart';

abstract interface class WorkspaceRepository {
  Future<Result<List<WorkspaceEntity>>> findMine();

  Future<Result<WorkspaceEntity>> findMineById(String workspaceId);

  /// The signed-in user becomes the new workspace's owner.
  Future<Result<WorkspaceEntity>> create(CreateWorkspaceParams params);

  /// Owners and admins only (`WorkspaceAccessDeniedFailure`).
  Future<Result<WorkspaceEntity>> update(
    String workspaceId,
    UpdateWorkspaceParams params,
  );

  /// The owner only (`WorkspaceAccessDeniedFailure`), with its members.
  Future<Result<void>> delete(String workspaceId);
}
