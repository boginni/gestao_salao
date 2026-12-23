import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/workspace_entity.dart';
import '../../domain/dto/entities/member_role_enum.dart';
import '../../domain/dto/params/create_workspace_params.dart';
import '../../domain/dto/params/update_workspace_params.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/failures/workspace_has_invoices_failure.dart';
import '../../domain/failures/workspace_name_is_empty_failure.dart';
import '../../domain/repositories/workspace_repository.dart';
import '../datasources/postgres_invoice_datasource.dart';
import '../datasources/postgres_member_datasource.dart';
import '../datasources/postgres_workspace_datasource.dart';

class WorkspaceRepositoryImpl implements WorkspaceRepository {
  const WorkspaceRepositoryImpl(
    this.datasource,
    this.memberDatasource,
    this.invoiceDatasource,
  );

  final PostgresWorkspaceDatasource datasource;

  final PostgresMemberDatasource memberDatasource;

  final PostgresInvoiceDatasource invoiceDatasource;

  @override
  Future<Result<List<WorkspaceEntity>>> findByMember(String userId) async {
    try {
      return Result.success(await datasource.findByMember(userId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<WorkspaceEntity>> create(
    CreateWorkspaceParams params, {
    required String ownerUserId,
  }) async {
    final trimmedParams = CreateWorkspaceParams(
      name: params.name.trim(),
      address: params.address.trim(),
    );

    if (trimmedParams.name.isEmpty) {
      return Result.failure(WorkspaceNameIsEmptyFailure(StackTrace.current));
    }

    try {
      return Result.success(
        await datasource.createWithOwner(
          trimmedParams,
          ownerUserId: ownerUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<WorkspaceEntity>> update(
    String workspaceId,
    UpdateWorkspaceParams params, {
    required String requestedByUserId,
  }) async {
    final trimmedParams = UpdateWorkspaceParams(
      name: params.name.trim(),
      address: params.address.trim(),
    );

    if (trimmedParams.name.isEmpty) {
      return Result.failure(WorkspaceNameIsEmptyFailure(StackTrace.current));
    }

    try {
      final canManageWorkspace = await memberDatasource.canManageMembers(
        workspaceId,
        userId: requestedByUserId,
      );

      if (canManageWorkspace == false) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      return Result.success(
        await datasource.update(
          workspaceId,
          trimmedParams,
          changedByUserId: requestedByUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> delete(
    String workspaceId, {
    required String requestedByUserId,
  }) async {
    try {
      final requesterRole = await memberDatasource.findRole(
        workspaceId,
        requestedByUserId,
      );
      final isOwner = requesterRole == MemberRoleEnum.owner;

      if (isOwner == false) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final hasInvoices = await invoiceDatasource.existsInWorkspace(
        workspaceId,
      );

      if (hasInvoices) {
        return Result.failure(WorkspaceHasInvoicesFailure(StackTrace.current));
      }

      await datasource.delete(workspaceId);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
