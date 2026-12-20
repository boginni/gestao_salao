import '../../../domain/repositories/workspace_repository.dart';
import 'workspaces_store.dart';

class WorkspacesController {
  const WorkspacesController(
    this.repository, {
    required this.store,
  });

  final WorkspaceRepository repository;

  final WorkspacesStore store;

  Future<void> init() => loadWorkspaces();

  /// The store is kept between visits: workspaces already shown stay on
  /// screen while they are loaded again, for one created meanwhile.
  Future<void> loadWorkspaces() async {
    final areWorkspacesShown = store.state is WorkspacesStoreSuccessState;

    if (!areWorkspacesShown) {
      store.state = WorkspacesStoreState.loading();
    }

    final result = await repository.findMine();

    if (result.isFailure) {
      store.state = WorkspacesStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final workspaces = result.success;

    if (workspaces.isEmpty) {
      store.state = WorkspacesStoreState.empty();

      return;
    }

    store.state = WorkspacesStoreState.success(workspaces);
  }
}
