import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/invoice_has_no_danfse_failure.dart';
import '../../../domain/failures/invoice_not_found_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/logic/invoice_data_format.dart';
import '../../../domain/repositories/invoice_repository.dart';
import 'workspace_invoice_danfse_store.dart';

class WorkspaceInvoiceDanfseController {
  const WorkspaceInvoiceDanfseController(
    this.repository, {
    required this.store,
    required this.workspaceId,
    required this.invoiceId,
    this.invoiceDataFormat = const InvoiceDataFormat(),
  });

  final InvoiceRepository repository;

  final WorkspaceInvoiceDanfseStore store;

  final String? workspaceId;

  final String? invoiceId;

  final InvoiceDataFormat invoiceDataFormat;

  /// An issued invoice never changes, so a PDF already shown isn't loaded
  /// again.
  Future<void> init() async {
    final hasWorkspaceId = workspaceId?.isNotEmpty ?? false;
    final hasInvoiceId = invoiceId?.isNotEmpty ?? false;
    final hasValidParams = hasWorkspaceId && hasInvoiceId;

    if (hasValidParams == false) {
      store.state = WorkspaceInvoiceDanfseStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    if (store.state is WorkspaceInvoiceDanfseStoreSuccessState) {
      return;
    }

    store.state = WorkspaceInvoiceDanfseStoreState.loading();

    final result = await repository.findById(
      workspaceId ?? '',
      invoiceId ?? '',
    );

    if (result.isFailure) {
      store.state = WorkspaceInvoiceDanfseStoreState.failure(result.failure);

      final isExpected =
          result.failure is InvoiceNotFoundFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    final invoice = result.success;
    final lastInvoiceData = invoice.events.lastOrNull?.data ?? const {};
    final pdfBytes = invoiceDataFormat.danfsePdf(lastInvoiceData);

    if (pdfBytes == null) {
      store.state = WorkspaceInvoiceDanfseStoreState.failure(
        InvoiceHasNoDanfseFailure(StackTrace.current),
      );
      return;
    }

    store.state = WorkspaceInvoiceDanfseStoreState.success(
      pdfBytes: pdfBytes,
      invoiceNumber: invoice.number,
    );
  }
}
