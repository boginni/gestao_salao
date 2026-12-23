import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/client_entity.dart';
import '../dto/params/client_params.dart';

/// Every member of the workspace manages its clients.
abstract interface class ClientRepository {
  Future<Result<List<ClientEntity>>> findByWorkspace(String workspaceId);

  /// Fails with `ClientNotFoundFailure` when it isn't in the workspace.
  Future<Result<ClientEntity>> findById(String workspaceId, String clientId);

  /// Fails with `InvalidClientParamsFailure` before sending anything when
  /// [params] can't be saved.
  Future<Result<ClientEntity>> create(String workspaceId, ClientParams params);

  /// Fails like [create], and with `ClientNotFoundFailure`.
  Future<Result<ClientEntity>> update(
    String workspaceId,
    String clientId,
    ClientParams params,
  );

  Future<Result<void>> delete(String workspaceId, String clientId);
}
