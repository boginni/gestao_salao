import 'package:dio/dio.dart';

import '../../domain/dto/entities/session_entity.dart';
import '../../domain/dto/params/session_item_params.dart';
import '../../domain/dto/params/session_params.dart';
import '../../domain/failures/invalid_session_params_failure.dart';
import '../../domain/failures/session_not_found_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../dto/models/session_model.dart';

/// Throws `WorkspaceAccessDeniedFailure`, `InvalidSessionParamsFailure` and
/// `SessionNotFoundFailure` as the server answers them.
class SessionDatasource {
  const SessionDatasource(this.dio);

  final Dio dio;

  String sessionPath(String workspaceId, String sessionId) {
    return '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/sessions/${Uri.encodeComponent(sessionId)}';
  }

  String clientSessionsPath(String workspaceId, String clientId) {
    return '/workspaces/${Uri.encodeComponent(workspaceId)}'
        '/clients/${Uri.encodeComponent(clientId)}/sessions';
  }

  Future<List<SessionEntity>> findByClient(
    String workspaceId,
    String clientId,
  ) async {
    try {
      final response = await dio.get<List<dynamic>>(
        clientSessionsPath(workspaceId, clientId),
      );
      final sessions = response.data ?? [];

      return sessions
          .cast<Map<String, dynamic>>()
          .map(SessionModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<SessionEntity> findById(String workspaceId, String sessionId) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        sessionPath(workspaceId, sessionId),
      );

      return SessionModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<SessionEntity> create(
    String workspaceId,
    String clientId,
    SessionParams params,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        clientSessionsPath(workspaceId, clientId),
        data: {'state': params.state.name, 'observations': params.observations},
      );

      return SessionModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<SessionEntity> update(
    String workspaceId,
    String sessionId,
    SessionParams params,
  ) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>(
        sessionPath(workspaceId, sessionId),
        data: {'state': params.state.name, 'observations': params.observations},
      );

      return SessionModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<SessionEntity> addItem(
    String workspaceId,
    String sessionId,
    SessionItemParams params,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '${sessionPath(workspaceId, sessionId)}/items',
        data: {
          'catalogItemId': params.catalogItemId,
          'name': params.name,
          'quantityUsed': params.quantityUsed,
          'isTakenFromStock': params.isTakenFromStock,
          'observations': params.observations,
        },
      );

      return SessionModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<SessionEntity> removeItem(
    String workspaceId,
    String sessionId,
    String sessionItemId,
  ) async {
    try {
      final response = await dio.delete<Map<String, dynamic>>(
        '${sessionPath(workspaceId, sessionId)}'
        '/items/${Uri.encodeComponent(sessionItemId)}',
      );

      return SessionModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// The server's expected answers, or the error itself.
  Exception failureFromAnswer(DioException error) {
    return switch (error.response?.statusCode) {
      400 => InvalidSessionParamsFailure(error.stackTrace),
      403 => WorkspaceAccessDeniedFailure(error.stackTrace),
      404 => SessionNotFoundFailure(error.stackTrace),
      _ => error,
    };
  }
}
