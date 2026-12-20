import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/legal_entity_repository.dart';
import 'workspace_legal_entities_store.dart';

class WorkspaceLegalEntitiesController {
  const WorkspaceLegalEntitiesController(
    this.repository, {
    required this.store,
    required this.workspaceId,
  });

  final LegalEntityRepository repository;

  final WorkspaceLegalEntitiesStore store;

  final String workspaceId;

  Future<void> init() => loadLegalEntities();

  /// A worker opening the admin module is expected, so being denied isn't
  /// reported as an error. What is already shown stays on screen while it
  /// loads again, for one registered or edited meanwhile.
  Future<void> loadLegalEntities() async {
    final isAnythingShown =
        store.state is WorkspaceLegalEntitiesStoreSuccessState ||
        store.state is WorkspaceLegalEntitiesStoreEmptyState;

    if (!isAnythingShown) {
      store.state = WorkspaceLegalEntitiesStoreState.loading();
    }

    final result = await repository.findByWorkspace(workspaceId);

    if (result.isFailure) {
      store.state = WorkspaceLegalEntitiesStoreState.failure(result.failure);

      final isAccessDenied = result.failure is WorkspaceAccessDeniedFailure;

      if (isAccessDenied) {
        return;
      }

      result.failure.throwError();
    }

    final legalEntities = result.success;

    if (legalEntities.isEmpty) {
      store.state = WorkspaceLegalEntitiesStoreState.empty();
      return;
    }

    store.state = WorkspaceLegalEntitiesStoreState.success(legalEntities);
  }
}
