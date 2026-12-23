import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/dps_entity.dart';
import '../dto/entities/nfse_issue_response_entity.dart';

/// Issues NFS-e with a tax authority: the national one, a provider or a fake.
abstract interface class NfseRepository {
  /// A rejected DPS is an answer, not a failure. Failures are for an
  /// authority that couldn't be reached or answered nonsense.
  Future<Result<NfseIssueResponseEntity>> issue(DpsEntity dps);
}
