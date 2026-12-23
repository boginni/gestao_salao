import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../domain/dto/entities/stock_movement_entity.dart';
import '../../domain/dto/params/stock_movement_params.dart';
import '../../domain/failures/catalog_item_not_found_failure.dart';
import '../../domain/failures/invalid_stock_movement_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/stock_movement_repository.dart';
import '../datasources/postgres_catalog_item_datasource.dart';
import '../datasources/postgres_member_datasource.dart';
import '../datasources/postgres_stock_movement_datasource.dart';

class StockMovementRepositoryImpl implements StockMovementRepository {
  const StockMovementRepositoryImpl(
    this.datasource,
    this.catalogItemDatasource,
    this.memberDatasource,
  );

  final PostgresStockMovementDatasource datasource;

  final PostgresCatalogItemDatasource catalogItemDatasource;

  final PostgresMemberDatasource memberDatasource;

  Future<bool> isOutsider(String workspaceId, String userId) async {
    final role = await memberDatasource.findRole(workspaceId, userId);

    return role == null;
  }

  Future<bool> cannotManage(String workspaceId, String userId) async {
    final canManage = await memberDatasource.canManageMembers(
      workspaceId,
      userId: userId,
    );

    return canManage == false;
  }

  Future<CatalogItemKindEnum?> kindOf(
    String workspaceId,
    String catalogItemId,
  ) async {
    final catalogItem = await catalogItemDatasource.findById(
      workspaceId,
      catalogItemId,
    );

    return catalogItem?.kind;
  }

  @override
  Future<Result<List<StockMovementEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  }) async {
    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      return Result.success(await datasource.findByWorkspace(workspaceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<StockMovementEntity>>> findByItem(
    String workspaceId,
    String catalogItemId, {
    required String requestedByUserId,
  }) async {
    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      if (await kindOf(workspaceId, catalogItemId) == null) {
        return Result.failure(CatalogItemNotFoundFailure(StackTrace.current));
      }

      return Result.success(
        await datasource.findByItem(workspaceId, catalogItemId),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<StockMovementEntity>> record(
    String workspaceId,
    String catalogItemId,
    StockMovementParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = StockMovementParams(
      direction: params.direction,
      quantity: params.quantity,
      reason: params.reason.trim(),
    );
    final quantity = normalizedParams.quantity;
    final hasDirection = normalizedParams.direction != null;
    final isQuantityAboveZero = quantity != null && quantity > 0;
    final isValid = hasDirection && isQuantityAboveZero;

    if (isValid == false) {
      return Result.failure(
        InvalidStockMovementParamsFailure(StackTrace.current),
      );
    }

    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final kind = await kindOf(workspaceId, catalogItemId);

      if (kind == null) {
        return Result.failure(CatalogItemNotFoundFailure(StackTrace.current));
      }

      if (kind == CatalogItemKindEnum.service) {
        return Result.failure(
          InvalidStockMovementParamsFailure(StackTrace.current),
        );
      }

      return Result.success(
        await datasource.insert(
          workspaceId,
          catalogItemId,
          normalizedParams,
          createdByUserId: requestedByUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
