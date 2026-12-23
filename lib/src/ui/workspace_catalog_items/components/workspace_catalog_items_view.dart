import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../workspace_catalog_item_form/workspace_catalog_item_form_route.dart';
import '../../workspace_product_stock/workspace_product_stock_route.dart';
import '../controllers/workspace_catalog_items_controller.dart';
import '../controllers/workspace_catalog_items_store.dart';
import 'workspace_catalog_items_empty_component.dart';
import 'workspace_catalog_items_failure_component.dart';
import 'workspace_catalog_items_success_component.dart';

/// The services or the products module.
class WorkspaceCatalogItemsView extends StatefulWidget {
  const WorkspaceCatalogItemsView({
    super.key,
    required this.controller,
  });

  final WorkspaceCatalogItemsController controller;

  @override
  State<WorkspaceCatalogItemsView> createState() =>
      _WorkspaceCatalogItemsViewState();
}

class _WorkspaceCatalogItemsViewState extends State<WorkspaceCatalogItemsView> {
  WorkspaceCatalogItemsController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openRegistration() {
    context.goToRoute(
      WorkspaceCatalogItemCreationRoute(
        workspaceId: controller.workspaceId,
        kind: controller.kind,
      ),
    );
  }

  void openEdition(CatalogItemEntity catalogItem) {
    context.goToRoute(
      WorkspaceCatalogItemEditionRoute(
        workspaceId: controller.workspaceId,
        catalogItemId: catalogItem.id,
      ),
    );
  }

  void openStock(CatalogItemEntity catalogItem) {
    context.goToRoute(
      WorkspaceProductStockRoute(
        workspaceId: controller.workspaceId,
        catalogItemId: catalogItem.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.store,
      builder: (context, child) {
        return switch (controller.store.state) {
          WorkspaceCatalogItemsStoreInitialState() => const SizedBox.shrink(),
          WorkspaceCatalogItemsStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          WorkspaceCatalogItemsStoreEmptyState() =>
            WorkspaceCatalogItemsEmptyComponent(
              kind: controller.kind,
              onRegister: openRegistration,
            ),
          WorkspaceCatalogItemsStoreSuccessState(:final catalogItems) =>
            WorkspaceCatalogItemsSuccessComponent(
              kind: controller.kind,
              catalogItems: catalogItems,
              onAdd: openRegistration,
              onEdit: openEdition,
              onOpenStock: openStock,
            ),
          WorkspaceCatalogItemsStoreFailureState() =>
            WorkspaceCatalogItemsFailureComponent(
              kind: controller.kind,
              onTryAgain: controller.loadCatalogItems,
            ),
        };
      },
    );
  }
}
