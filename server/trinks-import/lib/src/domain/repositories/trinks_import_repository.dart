import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/trinks_establishment_entity.dart';
import '../dto/entities/trinks_import_outcome_entity.dart';

/// Reads from Trinks only; writes into Gestão Salão through its own
/// repositories, so every rule and the change history apply.
abstract interface class TrinksImportRepository {
  Future<Result<List<TrinksEstablishmentEntity>>> findEstablishments();

  /// Clients, services and products of [establishmentId] into
  /// [workspaceId], as [importedByUserEmail], who must own or administer
  /// it. A record whose name (or a client's CPF) is already there is
  /// skipped, so running it again adds only what is new. Fails with
  /// `ImportUserNotFoundFailure` for an unknown email.
  Future<Result<List<TrinksImportOutcomeEntity>>> importEstablishment(
    String establishmentId, {
    required String workspaceId,
    required String importedByUserEmail,
  });
}
