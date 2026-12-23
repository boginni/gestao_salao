import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/item_price_entity.dart';
import '../../domain/dto/entities/price_table_entity.dart';
import '../../domain/dto/params/item_price_params.dart';
import '../../domain/dto/params/price_table_params.dart';
import '../../domain/failures/invalid_price_table_params_failure.dart';
import '../../domain/failures/price_table_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/price_table_repository.dart';
import '../datasources/postgres_member_datasource.dart';
import '../datasources/postgres_price_table_datasource.dart';

class PriceTableRepositoryImpl implements PriceTableRepository {
  const PriceTableRepositoryImpl(this.datasource, this.memberDatasource);

  final PostgresPriceTableDatasource datasource;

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

  @override
  Future<Result<List<PriceTableEntity>>> findByWorkspace(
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
  Future<Result<PriceTableEntity>> create(
    String workspaceId,
    PriceTableParams params, {
    required String requestedByUserId,
  }) async {
    final name = params.name.trim();

    if (name.isEmpty) {
      return Result.failure(InvalidPriceTableParamsFailure(StackTrace.current));
    }

    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      return Result.success(
        await datasource.insert(
          workspaceId,
          name,
          changedByUserId: requestedByUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<PriceTableEntity>> rename(
    String workspaceId,
    String priceTableId,
    PriceTableParams params, {
    required String requestedByUserId,
  }) async {
    final name = params.name.trim();

    if (name.isEmpty) {
      return Result.failure(InvalidPriceTableParamsFailure(StackTrace.current));
    }

    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final priceTable = await datasource.rename(
        workspaceId,
        priceTableId,
        name,
        changedByUserId: requestedByUserId,
      );

      if (priceTable == null) {
        return Result.failure(PriceTableNotFoundFailure(StackTrace.current));
      }

      return Result.success(priceTable);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<ItemPriceEntity>>> findPrices(
    String workspaceId,
    String priceTableId, {
    required String requestedByUserId,
  }) async {
    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final doesPriceTableExist = await datasource.exists(
        workspaceId,
        priceTableId,
      );

      if (doesPriceTableExist == false) {
        return Result.failure(PriceTableNotFoundFailure(StackTrace.current));
      }

      return Result.success(
        await datasource.findPrices(workspaceId, priceTableId),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ItemPriceEntity>> setPrice(
    String workspaceId,
    String priceTableId,
    String catalogItemId,
    ItemPriceParams params, {
    required String requestedByUserId,
  }) async {
    final priceCents = params.priceCents;

    if (priceCents == null || priceCents < 0) {
      return Result.failure(InvalidPriceTableParamsFailure(StackTrace.current));
    }

    try {
      if (await cannotManage(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final itemPrice = await datasource.setPrice(
        workspaceId,
        priceTableId,
        catalogItemId,
        priceCents,
        changedByUserId: requestedByUserId,
      );

      if (itemPrice == null) {
        return Result.failure(PriceTableNotFoundFailure(StackTrace.current));
      }

      return Result.success(itemPrice);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
