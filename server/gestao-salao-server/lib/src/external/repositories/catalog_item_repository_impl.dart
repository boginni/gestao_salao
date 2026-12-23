import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/catalog_item_entity.dart';
import '../../domain/dto/params/catalog_item_params.dart';
import '../../domain/failures/catalog_item_not_found_failure.dart';
import '../../domain/failures/invalid_catalog_item_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/logic/catalog_item_params_format.dart';
import '../../domain/repositories/catalog_item_repository.dart';
import '../datasources/postgres_catalog_item_datasource.dart';
import '../datasources/postgres_member_datasource.dart';

class CatalogItemRepositoryImpl implements CatalogItemRepository {
  const CatalogItemRepositoryImpl(
    this.datasource,
    this.memberDatasource, {
    this.paramsFormat = const CatalogItemParamsFormat(),
  });

  final PostgresCatalogItemDatasource datasource;

  final PostgresMemberDatasource memberDatasource;

  final CatalogItemParamsFormat paramsFormat;

  Future<bool> cannotManage(String workspaceId, String userId) async {
    final canManage = await memberDatasource.canManageMembers(
      workspaceId,
      userId: userId,
    );

    return canManage == false;
  }

  @override
  Future<Result<List<CatalogItemEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  }) async {
    try {
      final role = await memberDatasource.findRole(
        workspaceId,
        requestedByUserId,
      );

      if (role == null) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      return Result.success(await datasource.findByWorkspace(workspaceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<CatalogItemEntity>> create(
    String workspaceId,
    CatalogItemParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = paramsFormat.normalize(params);

    if (paramsFormat.isValid(normalizedParams) == false) {
      return Result.failure(
        InvalidCatalogItemParamsFailure(StackTrace.current),
      );
    }

    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      return Result.success(
        await datasource.insert(
          workspaceId,
          normalizedParams,
          changedByUserId: requestedByUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<CatalogItemEntity>> update(
    String workspaceId,
    String catalogItemId,
    CatalogItemParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = paramsFormat.normalize(params);

    if (paramsFormat.isValid(normalizedParams) == false) {
      return Result.failure(
        InvalidCatalogItemParamsFailure(StackTrace.current),
      );
    }

    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final updatedItem = await datasource.update(
        workspaceId,
        catalogItemId,
        normalizedParams,
        changedByUserId: requestedByUserId,
      );

      if (updatedItem == null) {
        return Result.failure(CatalogItemNotFoundFailure(StackTrace.current));
      }

      return Result.success(updatedItem);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> delete(
    String workspaceId,
    String catalogItemId, {
    required String requestedByUserId,
  }) async {
    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final wasDeleted = await datasource.delete(
        workspaceId,
        catalogItemId,
        changedByUserId: requestedByUserId,
      );

      if (wasDeleted == false) {
        return Result.failure(CatalogItemNotFoundFailure(StackTrace.current));
      }

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
