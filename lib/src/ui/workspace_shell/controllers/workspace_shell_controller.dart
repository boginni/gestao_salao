import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/repositories/workspace_repository.dart';
import 'workspace_shell_store.dart';

class WorkspaceShellController {
  const WorkspaceShellController(
    this.repository, {
    required this.store,
    required this.workspaceId,
  });

  final WorkspaceRepository repository;

  final WorkspaceShellStore store;

  final String? workspaceId;

  Future<void> init() => loadWorkspace();

  /// The store is kept between visits: a workspace already shown stays on
  /// screen while it is loaded again, for a name changed meanwhile.
  Future<void> loadWorkspace() async {
    final workspaceId = this.workspaceId ?? '';

    if (workspaceId.isEmpty) {
      store.state = WorkspaceShellStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );

      return;
    }

    final isWorkspaceShown = store.state is WorkspaceShellStoreSuccessState;

    if (!isWorkspaceShown) {
      store.state = WorkspaceShellStoreState.loading();
    }

    final result = await repository.findMineById(workspaceId);

    if (result.isFailure) {
      store.state = WorkspaceShellStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = WorkspaceShellStoreState.success(result.success);
  }
}
