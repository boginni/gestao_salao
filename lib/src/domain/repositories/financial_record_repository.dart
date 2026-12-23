import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/financial_record_entity.dart';
import '../dto/entities/financial_summary_entity.dart';
import '../dto/params/financial_record_params.dart';

/// Only owners and admins see and record money; anyone else gets a
/// `WorkspaceAccessDeniedFailure`.
abstract interface class FinancialRecordRepository {
  Future<Result<FinancialSummaryEntity>> findSummary(String workspaceId);

  /// Fails with `FinancialRecordNotFoundFailure` when the workspace has no
  /// record with that id.
  Future<Result<FinancialRecordEntity>> findById(
    String workspaceId,
    String recordId,
  );

  /// Fails with `InvalidFinancialRecordParamsFailure` before sending an
  /// amount that isn't above 0 or an empty description.
  Future<Result<void>> record(
    String workspaceId,
    FinancialRecordParams params,
  );
}
