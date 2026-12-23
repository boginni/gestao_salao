import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/client_entity.dart';
import '../../domain/dto/params/client_params.dart';
import '../../domain/failures/client_not_found_failure.dart';
import '../../domain/failures/invalid_client_params_failure.dart';
import '../../domain/logic/client_params_format.dart';
import '../../domain/repositories/client_repository.dart';
import '../datasources/client_datasource.dart';

class ClientRepositoryImpl implements ClientRepository {
  const ClientRepositoryImpl(
    this.datasource, {
    this.paramsFormat = const ClientParamsFormat(),
  });

  final ClientDatasource datasource;

  final ClientParamsFormat paramsFormat;

  @override
  Future<Result<List<ClientEntity>>> findByWorkspace(String workspaceId) async {
    try {
      return Result.success(await datasource.findByWorkspace(workspaceId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ClientEntity>> findById(
    String workspaceId,
    String clientId,
  ) async {
    try {
      final clients = await datasource.findByWorkspace(workspaceId);
      final client = clients
          .where((client) => client.id == clientId)
          .firstOrNull;

      if (client == null) {
        return Result.failure(ClientNotFoundFailure(StackTrace.current));
      }

      return Result.success(client);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ClientEntity>> create(
    String workspaceId,
    ClientParams params,
  ) async {
    final normalizedParams = paramsFormat.normalize(params);
    final hasInvalidParams = paramsFormat.isValid(normalizedParams) == false;

    if (hasInvalidParams) {
      return Result.failure(InvalidClientParamsFailure(StackTrace.current));
    }

    try {
      return Result.success(
        await datasource.create(workspaceId, normalizedParams),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<ClientEntity>> update(
    String workspaceId,
    String clientId,
    ClientParams params,
  ) async {
    final normalizedParams = paramsFormat.normalize(params);
    final hasInvalidParams = paramsFormat.isValid(normalizedParams) == false;

    if (hasInvalidParams) {
      return Result.failure(InvalidClientParamsFailure(StackTrace.current));
    }

    try {
      return Result.success(
        await datasource.update(workspaceId, clientId, normalizedParams),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> delete(String workspaceId, String clientId) async {
    try {
      return Result.success(await datasource.delete(workspaceId, clientId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
