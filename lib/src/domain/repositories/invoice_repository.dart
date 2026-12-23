import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/invoice_entity.dart';
import '../dto/entities/invoice_summary_entity.dart';
import '../dto/params/invoice_issuing_params.dart';

/// Owners and admins only: anyone else fails with
/// `WorkspaceAccessDeniedFailure`.
abstract interface class InvoiceRepository {
  /// Newest first.
  Future<Result<List<InvoiceSummaryEntity>>> findByWorkspace(
    String workspaceId,
  );

  /// Fails with `InvoiceNotFoundFailure` when it isn't in the workspace.
  Future<Result<InvoiceEntity>> findById(String workspaceId, String invoiceId);

  /// Being rejected or getting no answer from the authority is still a
  /// success: the invoice's last event says what happened. Fails with
  /// `InvalidInvoiceParamsFailure` for records not in the workspace, or a
  /// product.
  Future<Result<InvoiceEntity>> issue(
    String workspaceId,
    InvoiceIssuingParams params,
  );
}
