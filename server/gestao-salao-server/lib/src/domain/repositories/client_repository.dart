import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/client_entity.dart';
import '../dto/params/client_params.dart';

/// Every member manages clients; anyone else gets a
/// `WorkspaceAccessDeniedFailure`.
abstract interface class ClientRepository {
  Future<Result<List<ClientEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  });

  /// Fails with `InvalidClientParamsFailure` for a missing name or an
  /// invalid CPF.
  Future<Result<ClientEntity>> create(
    String workspaceId,
    ClientParams params, {
    required String requestedByUserId,
  });

  /// Like [create], and fails with `ClientNotFoundFailure`.
  Future<Result<ClientEntity>> update(
    String workspaceId,
    String clientId,
    ClientParams params, {
    required String requestedByUserId,
  });

  /// Fails with `ClientNotFoundFailure`.
  Future<Result<void>> delete(
    String workspaceId,
    String clientId, {
    required String requestedByUserId,
  });
}
