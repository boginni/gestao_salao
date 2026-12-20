import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/workspace_entity.dart';
import '../../domain/dto/params/create_workspace_params.dart';
import '../../domain/dto/params/update_workspace_params.dart';
import '../../domain/failures/workspace_not_found_failure.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../datasources/workspace_datasource.dart';

class WorkspaceRepositoryImpl implements WorkspaceRepository {
  const WorkspaceRepositoryImpl(this.datasource);

  final WorkspaceDatasource datasource;

  @override
  Future<Result<List<WorkspaceEntity>>> findMine() async {
    try {
      return Result.success(await datasource.findMine());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<WorkspaceEntity>> findMineById(String workspaceId) async {
    try {
      final workspaces = await datasource.findMine();
      final workspace = workspaces
          .where((workspace) => workspace.id == workspaceId)
          .firstOrNull;

      if (workspace == null) {
        return Result.failure(
          WorkspaceNotFoundFailure(workspaceId, StackTrace.current),
        );
      }

      return Result.success(workspace);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<WorkspaceEntity>> create(CreateWorkspaceParams params) async {
    final trimmedParams = CreateWorkspaceParams(
      name: params.name.trim(),
      address: params.address.trim(),
    );

    try {
      return Result.success(await datasource.create(trimmedParams));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<WorkspaceEntity>> update(
    String workspaceId,
    UpdateWorkspaceParams params,
  ) async {
    final trimmedParams = UpdateWorkspaceParams(
      name: params.name.trim(),
      address: params.address.trim(),
    );

    try {
      return Result.success(
        await datasource.update(workspaceId, trimmedParams),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> delete(String workspaceId) async {
    try {
      await datasource.delete(workspaceId);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
