import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/legal_entity_entity.dart';
import '../dto/params/legal_entity_params.dart';

/// Owners and admins only; anyone else gets a `WorkspaceAccessDeniedFailure`.
abstract interface class LegalEntityRepository {
  Future<Result<List<LegalEntityEntity>>> findByWorkspace(String workspaceId);

  /// Fails with `LegalEntityNotFoundFailure` when it isn't in the workspace.
  Future<Result<LegalEntityEntity>> findById(
    String workspaceId,
    String legalEntityId,
  );

  /// Fails with `InvalidLegalEntityParamsFailure` before sending anything
  /// when [params] can't be saved, and with `LegalEntityAlreadyExistsFailure`
  /// when the CNPJ is already in the workspace.
  Future<Result<LegalEntityEntity>> create(
    String workspaceId,
    LegalEntityParams params,
  );

  /// Fails like [create], and with `LegalEntityNotFoundFailure`.
  Future<Result<LegalEntityEntity>> update(
    String workspaceId,
    String legalEntityId,
    LegalEntityParams params,
  );
}
