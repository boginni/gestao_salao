import '../../../domain/repositories/stock_movement_repository.dart';
import 'workspace_stock_movements_store.dart';

class WorkspaceStockMovementsController {
  const WorkspaceStockMovementsController(
    this.repository, {
    required this.store,
    required this.workspaceId,
  });

  final StockMovementRepository repository;

  final WorkspaceStockMovementsStore store;

  final String workspaceId;

  Future<void> init() => loadMovements();

  /// What is already shown stays on screen while it loads again.
  Future<void> loadMovements() async {
    final isNothingShown =
        store.state is! WorkspaceStockMovementsStoreSuccessState;

    if (isNothingShown) {
      store.state = WorkspaceStockMovementsStoreState.loading();
    }

    final result = await repository.findByWorkspace(workspaceId);

    if (result.isFailure) {
      store.state = WorkspaceStockMovementsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = WorkspaceStockMovementsStoreState.success(result.success);
  }
}
