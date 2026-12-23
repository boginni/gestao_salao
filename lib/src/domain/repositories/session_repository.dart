import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/session_entity.dart';
import '../dto/params/session_item_params.dart';
import '../dto/params/session_params.dart';

/// Every member handles sessions. A session, client or item that isn't in
/// the workspace gives a `SessionNotFoundFailure`.
abstract interface class SessionRepository {
  /// The newest first.
  Future<Result<List<SessionEntity>>> findByClient(
    String workspaceId,
    String clientId,
  );

  Future<Result<SessionEntity>> findById(String workspaceId, String sessionId);

  Future<Result<SessionEntity>> create(
    String workspaceId,
    String clientId,
    SessionParams params,
  );

  Future<Result<SessionEntity>> update(
    String workspaceId,
    String sessionId,
    SessionParams params,
  );

  /// Fails with `InvalidSessionParamsFailure` before sending free text taken
  /// from stock, or taking from stock without a quantity.
  Future<Result<SessionEntity>> addItem(
    String workspaceId,
    String sessionId,
    SessionItemParams params,
  );

  Future<Result<SessionEntity>> removeItem(
    String workspaceId,
    String sessionId,
    String sessionItemId,
  );
}
