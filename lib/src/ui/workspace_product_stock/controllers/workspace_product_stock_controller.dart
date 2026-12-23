import '../../../domain/dto/params/stock_movement_params.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/repositories/stock_movement_repository.dart';
import 'workspace_product_stock_store.dart';

class WorkspaceProductStockController {
  const WorkspaceProductStockController(
    this.repository, {
    required this.store,
    required this.workspaceId,
    required this.catalogItemId,
  });

  final StockMovementRepository repository;

  final WorkspaceProductStockStore store;

  final String? workspaceId;

  final String? catalogItemId;

  Future<void> init() async {
    final hasWorkspaceId = workspaceId?.isNotEmpty ?? false;
    final hasCatalogItemId = catalogItemId?.isNotEmpty ?? false;
    final isMissingParams =
        hasWorkspaceId == false || hasCatalogItemId == false;

    if (isMissingParams) {
      store.state = WorkspaceProductStockStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    await loadProductStock();
  }

  /// What is already shown stays on screen while it loads again.
  Future<void> loadProductStock() async {
    final isNothingShown =
        store.state is! WorkspaceProductStockStoreSuccessState;

    if (isNothingShown) {
      store.state = WorkspaceProductStockStoreState.loading();
    }

    final result = await repository.findProductStock(
      workspaceId ?? '',
      catalogItemId ?? '',
    );

    if (result.isFailure) {
      store.state = WorkspaceProductStockStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = WorkspaceProductStockStoreState.success(result.success);
  }

  /// Clears the quantity and reason once saved, for the next movement.
  Future<void> record() async {
    final isFormValid = store.formKey.currentState?.validate() ?? false;
    final isRecordBlocked = isFormValid == false || store.isSaving;

    if (isRecordBlocked) {
      return;
    }

    store.isSaving = true;
    final result = await repository.record(
      workspaceId ?? '',
      catalogItemId ?? '',
      StockMovementParams(
        direction: store.direction,
        quantity: int.tryParse(store.quantityController.text.trim()),
        reason: store.reasonController.text,
      ),
    );

    store.isSaving = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.quantityController.clear();
    store.reasonController.clear();
    await loadProductStock();
  }
}
