import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/financial_record_entity.dart';
import '../dto/params/financial_record_params.dart';

/// Only owners and admins see and record money; anyone else gets a
/// `WorkspaceAccessDeniedFailure`.
abstract interface class FinancialRecordRepository {
  /// The newest first.
  Future<Result<List<FinancialRecordEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  });

  /// Money in or out with no invoice, such as rent or a cash sale. Fails
  /// with `InvalidFinancialRecordParamsFailure`.
  Future<Result<FinancialRecordEntity>> record(
    String workspaceId,
    FinancialRecordParams params, {
    required String requestedByUserId,
  });
}
