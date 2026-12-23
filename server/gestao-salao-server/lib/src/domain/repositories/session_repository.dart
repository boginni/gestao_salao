import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/session_entity.dart';
import '../dto/params/session_item_params.dart';
import '../dto/params/session_params.dart';

/// Every member handles sessions; anyone else gets a
/// `WorkspaceAccessDeniedFailure`. A session, client or item that isn't in
/// the workspace gives a `SessionNotFoundFailure`.
abstract interface class SessionRepository {
  /// The newest first.
  Future<Result<List<SessionEntity>>> findByClient(
    String workspaceId,
    String clientId, {
    required String requestedByUserId,
  });

  Future<Result<SessionEntity>> findById(
    String workspaceId,
    String sessionId, {
    required String requestedByUserId,
  });

  /// Fails with `InvalidSessionParamsFailure` for an unknown state.
  Future<Result<SessionEntity>> create(
    String workspaceId,
    String clientId,
    SessionParams params, {
    required String requestedByUserId,
  });

  Future<Result<SessionEntity>> update(
    String workspaceId,
    String sessionId,
    SessionParams params, {
    required String requestedByUserId,
  });

  /// Gives the session with the item added.
  Future<Result<SessionEntity>> addItem(
    String workspaceId,
    String sessionId,
    SessionItemParams params, {
    required String requestedByUserId,
  });

  /// A stock movement it made stays: stock is appended only, so a mistake
  /// is fixed with a movement the other way.
  Future<Result<SessionEntity>> removeItem(
    String workspaceId,
    String sessionId,
    String sessionItemId, {
    required String requestedByUserId,
  });
}
