import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/workspace_entity.dart';
import '../dto/params/create_workspace_params.dart';
import '../dto/params/update_workspace_params.dart';

abstract interface class WorkspaceRepository {
  Future<Result<List<WorkspaceEntity>>> findByMember(String userId);

  /// The user who creates the workspace becomes its `owner` member.
  Future<Result<WorkspaceEntity>> create(
    CreateWorkspaceParams params, {
    required String ownerUserId,
  });

  /// Owners and admins only; anyone else gets a
  /// `WorkspaceAccessDeniedFailure`.
  Future<Result<WorkspaceEntity>> update(
    String workspaceId,
    UpdateWorkspaceParams params, {
    required String requestedByUserId,
  });

  /// The owner only, with its members; anyone else gets a
  /// `WorkspaceAccessDeniedFailure`.
  Future<Result<void>> delete(
    String workspaceId, {
    required String requestedByUserId,
  });
}
