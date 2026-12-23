import '../../../domain/repositories/client_repository.dart';
import 'workspace_clients_store.dart';

class WorkspaceClientsController {
  const WorkspaceClientsController(
    this.repository, {
    required this.store,
    required this.workspaceId,
  });

  final ClientRepository repository;

  final WorkspaceClientsStore store;

  final String workspaceId;

  Future<void> init() => loadClients();

  /// What is already shown stays on screen while it loads again, for one
  /// registered, edited or deleted meanwhile.
  Future<void> loadClients() async {
    final isNothingShown =
        store.state is! WorkspaceClientsStoreSuccessState &&
        store.state is! WorkspaceClientsStoreEmptyState;

    if (isNothingShown) {
      store.state = WorkspaceClientsStoreState.loading();
    }

    final result = await repository.findByWorkspace(workspaceId);

    if (result.isFailure) {
      store.state = WorkspaceClientsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final clients = result.success;

    if (clients.isEmpty) {
      store.state = WorkspaceClientsStoreState.empty();
      return;
    }

    store.state = WorkspaceClientsStoreState.success(clients);
  }
}
