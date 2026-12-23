import 'package:dio/dio.dart';

import '../../domain/dto/entities/client_entity.dart';
import '../../domain/dto/params/client_params.dart';
import '../../domain/failures/client_not_found_failure.dart';
import '../../domain/failures/invalid_client_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../dto/models/client_model.dart';
import '../dto/models/client_params_model.dart';

/// Throws `WorkspaceAccessDeniedFailure`, `InvalidClientParamsFailure` and
/// `ClientNotFoundFailure` as the server answers them.
class ClientDatasource {
  const ClientDatasource(this.dio);

  final Dio dio;

  Future<List<ClientEntity>> findByWorkspace(String workspaceId) async {
    try {
      final response = await dio.get<List<dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/clients',
      );
      final items = response.data ?? [];

      return items
          .cast<Map<String, dynamic>>()
          .map(ClientModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<ClientEntity> create(String workspaceId, ClientParams params) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}/clients',
        data: ClientParamsModel.fromParams(params).toJson(),
      );

      return ClientModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<ClientEntity> update(
    String workspaceId,
    String clientId,
    ClientParams params,
  ) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/clients/${Uri.encodeComponent(clientId)}',
        data: ClientParamsModel.fromParams(params).toJson(),
      );

      return ClientModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<void> delete(String workspaceId, String clientId) async {
    try {
      await dio.delete<void>(
        '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/clients/${Uri.encodeComponent(clientId)}',
      );
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// The server's expected answers, or the error itself.
  Exception failureFromAnswer(DioException error) {
    return switch (error.response?.statusCode) {
      400 => InvalidClientParamsFailure(error.stackTrace),
      403 => WorkspaceAccessDeniedFailure(error.stackTrace),
      404 => ClientNotFoundFailure(error.stackTrace),
      _ => error,
    };
  }
}
