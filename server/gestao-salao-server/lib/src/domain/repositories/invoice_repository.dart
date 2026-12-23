import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/invoice_entity.dart';
import '../dto/entities/invoice_summary_entity.dart';
import '../dto/params/invoice_issuing_params.dart';

/// Owners and admins only: anyone else fails with
/// `WorkspaceAccessDeniedFailure`.
abstract interface class InvoiceRepository {
  /// Newest first.
  Future<Result<List<InvoiceSummaryEntity>>> findByWorkspace(
    String workspaceId, {
    required String requestedByUserId,
  });

  /// Fails with `InvoiceNotFoundFailure` when it isn't in the workspace.
  Future<Result<InvoiceEntity>> findById(
    String workspaceId,
    String invoiceId, {
    required String requestedByUserId,
  });

  /// Copies the legal entity, client and service into a new invoice and
  /// asks the authority to issue it. Being rejected or getting no answer is
  /// still a success: the returned invoice's last event says what happened.
  /// Fails with `InvalidInvoiceParamsFailure` for records not in the
  /// workspace or a product.
  Future<Result<InvoiceEntity>> issue(
    String workspaceId,
    InvoiceIssuingParams params, {
    required String requestedByUserId,
  });
}
