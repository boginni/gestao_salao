import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/session_entity.dart';
import '../../domain/dto/params/session_item_params.dart';
import '../../domain/dto/params/session_params.dart';
import '../../domain/failures/invalid_session_params_failure.dart';
import '../../domain/repositories/session_repository.dart';
import '../datasources/session_datasource.dart';

class SessionRepositoryImpl implements SessionRepository {
  const SessionRepositoryImpl(this.datasource);

  final SessionDatasource datasource;

  @override
  Future<Result<List<SessionEntity>>> findByClient(
    String workspaceId,
    String clientId,
  ) async {
    try {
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
    String sessionId,
  ) async {
    try {
      return Result.success(await datasource.findById(workspaceId, sessionId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SessionEntity>> create(
    String workspaceId,
    String clientId,
    SessionParams params,
  ) async {
    try {
      return Result.success(
        await datasource.create(
          workspaceId,
          clientId,
          SessionParams(
            state: params.state,
            observations: params.observations.trim(),
          ),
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
    SessionParams params,
  ) async {
    try {
      return Result.success(
        await datasource.update(
          workspaceId,
          sessionId,
          SessionParams(
            state: params.state,
            observations: params.observations.trim(),
          ),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SessionEntity>> addItem(
    String workspaceId,
    String sessionId,
    SessionItemParams params,
  ) async {
    final quantityUsed = params.quantityUsed;
    final hasCatalogItem = params.catalogItemId.isNotEmpty;
    final hasName = hasCatalogItem || params.name.trim().isNotEmpty;
    final isQuantityValid = quantityUsed == null || quantityUsed > 0;
    final canTakeFromStock = hasCatalogItem && quantityUsed != null;
    final isStockValid = params.isTakenFromStock == false || canTakeFromStock;
    final isValid = hasName && isQuantityValid && isStockValid;

    if (isValid == false) {
      return Result.failure(InvalidSessionParamsFailure(StackTrace.current));
    }

    try {
      return Result.success(
        await datasource.addItem(
          workspaceId,
          sessionId,
          SessionItemParams(
            catalogItemId: params.catalogItemId,
            name: params.name.trim(),
            quantityUsed: quantityUsed,
            isTakenFromStock: params.isTakenFromStock,
            observations: params.observations.trim(),
          ),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<SessionEntity>> removeItem(
    String workspaceId,
    String sessionId,
    String sessionItemId,
  ) async {
    try {
      return Result.success(
        await datasource.removeItem(workspaceId, sessionId, sessionItemId),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
