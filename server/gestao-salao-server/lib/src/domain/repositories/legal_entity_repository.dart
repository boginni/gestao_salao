import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/legal_entity_entity.dart';
import '../dto/params/legal_entity_params.dart';

/// Owners and admins only; anyone else gets a `WorkspaceAccessDeniedFailure`.
abstract interface class LegalEntityRepository {
  Future<Result<List<LegalEntityEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  });

  /// Fails with `InvalidLegalEntityParamsFailure` for a wrong CNPJ or a
  /// missing field, and `LegalEntityAlreadyExistsFailure` for a CNPJ the
  /// workspace already has.
  Future<Result<LegalEntityEntity>> create(
    String workspaceId,
    LegalEntityParams params, {
    required String requestedByUserId,
  });

  /// Fails as [create] does, and with `LegalEntityNotFoundFailure`.
  Future<Result<LegalEntityEntity>> update(
    String workspaceId,
    String legalEntityId,
    LegalEntityParams params, {
    required String requestedByUserId,
  });
}
