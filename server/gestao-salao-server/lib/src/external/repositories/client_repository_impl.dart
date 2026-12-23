import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/client_entity.dart';
import '../../domain/dto/params/client_params.dart';
import '../../domain/failures/client_not_found_failure.dart';
import '../../domain/failures/invalid_client_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/logic/client_params_format.dart';
import '../../domain/repositories/client_repository.dart';
import '../datasources/postgres_client_datasource.dart';
import '../datasources/postgres_member_datasource.dart';

class ClientRepositoryImpl implements ClientRepository {
  const ClientRepositoryImpl(
    this.datasource,
    this.memberDatasource, {
    this.paramsFormat = const ClientParamsFormat(),
  });

  final PostgresClientDatasource datasource;

  final PostgresMemberDatasource memberDatasource;

  final ClientParamsFormat paramsFormat;

  Future<bool> isOutsider(String workspaceId, String userId) async {
    final role = await memberDatasource.findRole(workspaceId, userId);

    return role == null;
  }

  @override
  Future<Result<List<ClientEntity>>> findByWorkspace(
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
  Future<Result<ClientEntity>> create(
    String workspaceId,
    ClientParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = paramsFormat.normalize(params);

    if (paramsFormat.isValid(normalizedParams) == false) {
      return Result.failure(InvalidClientParamsFailure(StackTrace.current));
    }

    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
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
  Future<Result<ClientEntity>> update(
    String workspaceId,
    String clientId,
    ClientParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = paramsFormat.normalize(params);

    if (paramsFormat.isValid(normalizedParams) == false) {
      return Result.failure(InvalidClientParamsFailure(StackTrace.current));
    }

    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final updatedClient = await datasource.update(
        workspaceId,
        clientId,
        normalizedParams,
        changedByUserId: requestedByUserId,
      );

      if (updatedClient == null) {
        return Result.failure(ClientNotFoundFailure(StackTrace.current));
      }

      return Result.success(updatedClient);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> delete(
    String workspaceId,
    String clientId, {
    required String requestedByUserId,
  }) async {
    try {
      if (await isOutsider(workspaceId, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final wasDeleted = await datasource.delete(
        workspaceId,
        clientId,
        changedByUserId: requestedByUserId,
      );

      if (wasDeleted == false) {
        return Result.failure(ClientNotFoundFailure(StackTrace.current));
      }

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
