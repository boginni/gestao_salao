import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../domain/dto/entities/session_entity.dart';
import '../../domain/dto/params/session_item_params.dart';
import '../../domain/dto/params/session_params.dart';
import '../../domain/failures/invalid_session_params_failure.dart';
import '../../domain/failures/session_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/repositories/session_repository.dart';
import '../datasources/postgres_catalog_item_datasource.dart';
import '../datasources/postgres_member_datasource.dart';
import '../datasources/postgres_session_datasource.dart';

class SessionRepositoryImpl implements SessionRepository {
  const SessionRepositoryImpl(
    this.datasource,
    this.catalogItemDatasource,
    this.memberDatasource,
  );

  final PostgresSessionDatasource datasource;

  final PostgresCatalogItemDatasource catalogItemDatasource;

  final PostgresMemberDatasource memberDatasource;

  Future<bool> isOutsider(String workspaceId, String userId) async {
    final role = await memberDatasource.findRole(workspaceId, userId);

    return role == null;
  }

  SessionParams normalized(SessionParams params) {
    return SessionParams(
      state: params.state,
      observations: params.observations.trim(),
    );
  }

  @override
  Future<Result<List<SessionEntity>>> findByClient(
    String workspaceId,
    String clientId, {
    required String requestedByUserId,
  }) async {
    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      if (await datasource.hasClient(workspaceId, clientId) == false) {
        return Result.failure(SessionNotFoundFailure(StackTrace.current));
      }

      return Result.success(
        await datasource.findByClient(workspaceId, clientId),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SessionEntity>> findById(
    String workspaceId,
    String sessionId, {
    required String requestedByUserId,
  }) async {
    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final session = await datasource.findById(workspaceId, sessionId);

      if (session == null) {
        return Result.failure(SessionNotFoundFailure(StackTrace.current));
      }

      return Result.success(session);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SessionEntity>> create(
    String workspaceId,
    String clientId,
    SessionParams params, {
    required String requestedByUserId,
  }) async {
    if (params.state == null) {
      return Result.failure(InvalidSessionParamsFailure(StackTrace.current));
    }

    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      if (await datasource.hasClient(workspaceId, clientId) == false) {
        return Result.failure(SessionNotFoundFailure(StackTrace.current));
      }

      return Result.success(
        await datasource.insert(
          workspaceId,
          clientId,
          normalized(params),
          changedByUserId: requestedByUserId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SessionEntity>> update(
    String workspaceId,
    String sessionId,
    SessionParams params, {
    required String requestedByUserId,
  }) async {
    if (params.state == null) {
      return Result.failure(InvalidSessionParamsFailure(StackTrace.current));
    }

    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final session = await datasource.update(
        workspaceId,
        sessionId,
        normalized(params),
        changedByUserId: requestedByUserId,
      );

      if (session == null) {
        return Result.failure(SessionNotFoundFailure(StackTrace.current));
      }

      return Result.success(session);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SessionEntity>> addItem(
    String workspaceId,
    String sessionId,
    SessionItemParams params, {
    required String requestedByUserId,
  }) async {
    final quantityUsed = params.quantityUsed;
    final isQuantityAboveZeroOrMissing =
        quantityUsed == null || quantityUsed > 0;
    final hasCatalogItem = params.catalogItemId.isNotEmpty;
    final hasFreeText = params.name.trim().isNotEmpty;
    final isNamed = hasCatalogItem || hasFreeText;
    final isFreeTextFromStock = params.isTakenFromStock && !hasCatalogItem;
    final isStockWithoutQuantity =
        params.isTakenFromStock && quantityUsed == null;
    final isValid =
        isQuantityAboveZeroOrMissing &&
        isNamed &&
        isFreeTextFromStock == false &&
        isStockWithoutQuantity == false;

    if (isValid == false) {
      return Result.failure(InvalidSessionParamsFailure(StackTrace.current));
    }

    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      var itemName = params.name.trim();

      if (hasCatalogItem) {
        final catalogItem = await catalogItemDatasource.findById(
          workspaceId,
          params.catalogItemId,
        );

        if (catalogItem == null) {
          return Result.failure(SessionNotFoundFailure(StackTrace.current));
        }

        final isServiceFromStock =
            params.isTakenFromStock &&
            catalogItem.kind == CatalogItemKindEnum.service;

        if (isServiceFromStock) {
          return Result.failure(
            InvalidSessionParamsFailure(StackTrace.current),
          );
        }

        itemName = catalogItem.name;
      }

      final session = await datasource.insertItem(
        workspaceId,
        sessionId,
        SessionItemParams(
          catalogItemId: params.catalogItemId,
          name: itemName,
          quantityUsed: quantityUsed,
          isTakenFromStock: params.isTakenFromStock,
          observations: params.observations.trim(),
        ),
        changedByUserId: requestedByUserId,
      );

      if (session == null) {
        return Result.failure(SessionNotFoundFailure(StackTrace.current));
      }

      return Result.success(session);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SessionEntity>> removeItem(
    String workspaceId,
    String sessionId,
    String sessionItemId, {
    required String requestedByUserId,
  }) async {
    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final session = await datasource.deleteItem(
        workspaceId,
        sessionId,
        sessionItemId,
        changedByUserId: requestedByUserId,
      );

      if (session == null) {
        return Result.failure(SessionNotFoundFailure(StackTrace.current));
      }

      return Result.success(session);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
