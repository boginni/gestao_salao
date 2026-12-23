import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/invoice_repository.dart';
import 'workspace_invoices_store.dart';

class WorkspaceInvoicesController {
  const WorkspaceInvoicesController(
    this.repository, {
    required this.store,
    required this.workspaceId,
  });

  final InvoiceRepository repository;

  final WorkspaceInvoicesStore store;

  final String workspaceId;

  Future<void> init() => loadInvoices();

  /// A worker opening the financial module is expected, so being denied
  /// isn't reported as an error. What is already shown stays on screen while
  /// it loads again, for one issued meanwhile.
  Future<void> loadInvoices() async {
    final isNothingShown =
        store.state is! WorkspaceInvoicesStoreSuccessState &&
        store.state is! WorkspaceInvoicesStoreEmptyState;

    if (isNothingShown) {
      store.state = WorkspaceInvoicesStoreState.loading();
    }

    final result = await repository.findByWorkspace(workspaceId);

    if (result.isFailure) {
      store.state = WorkspaceInvoicesStoreState.failure(result.failure);

      final isAccessDenied = result.failure is WorkspaceAccessDeniedFailure;

      if (isAccessDenied) {
        return;
      }

      result.failure.throwError();
    }

    final invoices = result.success;

    if (invoices.isEmpty) {
      store.state = WorkspaceInvoicesStoreState.empty();
      return;
    }

    store.state = WorkspaceInvoicesStoreState.success(invoices);
  }
}
