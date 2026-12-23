import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/invoice_not_found_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/invoice_repository.dart';
import 'workspace_invoice_details_store.dart';

class WorkspaceInvoiceDetailsController {
  const WorkspaceInvoiceDetailsController(
    this.repository, {
    required this.store,
    required this.workspaceId,
    required this.invoiceId,
  });

  final InvoiceRepository repository;

  final WorkspaceInvoiceDetailsStore store;

  final String? workspaceId;

  final String? invoiceId;

  /// Loads again on every visit, keeping what is shown meanwhile.
  Future<void> init() async {
    final hasWorkspaceId = workspaceId?.isNotEmpty ?? false;
    final hasInvoiceId = invoiceId?.isNotEmpty ?? false;
    final hasValidParams = hasWorkspaceId && hasInvoiceId;

    if (hasValidParams == false) {
      store.state = WorkspaceInvoiceDetailsStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    final isNothingShown =
        store.state is! WorkspaceInvoiceDetailsStoreSuccessState;

    if (isNothingShown) {
      store.state = WorkspaceInvoiceDetailsStoreState.loading();
    }

    final result = await repository.findById(
      workspaceId ?? '',
      invoiceId ?? '',
    );

    if (result.isFailure) {
      store.state = WorkspaceInvoiceDetailsStoreState.failure(result.failure);

      final isExpected =
          result.failure is InvoiceNotFoundFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    store.state = WorkspaceInvoiceDetailsStoreState.success(result.success);
  }

  void toggleEvent(String eventId) {
    final isExpanded = store.expandedEventIds.contains(eventId);

    store.expandedEventIds = isExpanded
        ? store.expandedEventIds.difference({eventId})
        : store.expandedEventIds.union({eventId});
  }
}
