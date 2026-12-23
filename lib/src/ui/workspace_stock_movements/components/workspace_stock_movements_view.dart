import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/stock_movement_entity.dart';
import '../../workspace_product_stock/workspace_product_stock_route.dart';
import '../controllers/workspace_stock_movements_controller.dart';
import '../controllers/workspace_stock_movements_store.dart';
import 'workspace_stock_movements_failure_component.dart';
import 'workspace_stock_movements_success_component.dart';

/// The stock movements module: every product's, the newest first.
class WorkspaceStockMovementsView extends StatefulWidget {
  const WorkspaceStockMovementsView({
    super.key,
    required this.controller,
  });

  final WorkspaceStockMovementsController controller;

  @override
  State<WorkspaceStockMovementsView> createState() =>
      _WorkspaceStockMovementsViewState();
}

class _WorkspaceStockMovementsViewState
    extends State<WorkspaceStockMovementsView> {
  WorkspaceStockMovementsController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openProduct(StockMovementEntity movement) {
    context.goToRoute(
      WorkspaceProductStockRoute(
        workspaceId: controller.workspaceId,
        catalogItemId: movement.catalogItemId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = controller.store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return switch (store.state) {
          WorkspaceStockMovementsStoreInitialState() => const SizedBox.shrink(),
          WorkspaceStockMovementsStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          WorkspaceStockMovementsStoreSuccessState(:final movements) =>
            WorkspaceStockMovementsSuccessComponent(
              movements: movements,
              onOpenProduct: openProduct,
            ),
          WorkspaceStockMovementsStoreFailureState() =>
            WorkspaceStockMovementsFailureComponent(
              onTryAgain: controller.loadMovements,
            ),
        };
      },
    );
  }
}
