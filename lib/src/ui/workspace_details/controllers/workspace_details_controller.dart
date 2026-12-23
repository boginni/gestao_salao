import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/failures/workspace_has_invoices_failure.dart';
import '../../../domain/repositories/workspace_repository.dart';
import 'workspace_details_store.dart';

class WorkspaceDetailsController {
  const WorkspaceDetailsController(
    this.repository, {
    required this.store,
    required this.workspaceId,
  });

  final WorkspaceRepository repository;

  final WorkspaceDetailsStore store;

  final String workspaceId;

  Future<void> init() => loadWorkspace();

  /// The store is kept between visits: the workspace already shown stays on
  /// screen while it is loaded again, for an edit made meanwhile.
  Future<void> loadWorkspace() async {
    final isNothingShown = store.state is! WorkspaceDetailsStoreSuccessState;

    if (isNothingShown) {
      store.state = WorkspaceDetailsStoreState.loading();
    }

    final result = await repository.findMineById(workspaceId);

    if (result.isFailure) {
      store.state = WorkspaceDetailsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = WorkspaceDetailsStoreState.success(result.success);
  }

  /// An admin trying is an answer the section shows (only the owner may), so
  /// it isn't reported as an error.
  Future<void> delete({required void Function() onDeleted}) async {
    if (store.isDeleting) {
      return;
    }

    store.deletionFailure = null;
    store.isDeleting = true;

    final result = await repository.delete(workspaceId);

    store.isDeleting = false;

    if (result.isFailure) {
      store.deletionFailure = result.failure;

      final isExpected =
          result.failure is WorkspaceAccessDeniedFailure ||
          result.failure is WorkspaceHasInvoicesFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    onDeleted();
  }
}
