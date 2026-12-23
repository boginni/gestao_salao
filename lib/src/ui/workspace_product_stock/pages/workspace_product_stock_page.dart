import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../components/workspace_product_stock_failure_component.dart';
import '../components/workspace_product_stock_success_component.dart';
import '../controllers/workspace_product_stock_controller.dart';
import '../controllers/workspace_product_stock_store.dart';

class WorkspaceProductStockPage extends StatefulWidget {
  const WorkspaceProductStockPage({
    super.key,
    required this.controller,
  });

  final WorkspaceProductStockController controller;

  @override
  State<WorkspaceProductStockPage> createState() =>
      _WorkspaceProductStockPageState();
}

class _WorkspaceProductStockPageState extends State<WorkspaceProductStockPage> {
  WorkspaceProductStockController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openProducts() {
    context.goToRoute(
      WorkspaceShellRoute(
        workspaceId: controller.workspaceId,
        module: WorkspaceModuleEnum.products,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.go_back,
          icon: const Icon(Icons.close),
          onPressed: openProducts,
        ),
        title: Text(l10n.stock),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return switch (controller.store.state) {
            WorkspaceProductStockStoreInitialState() => const SizedBox.shrink(),
            WorkspaceProductStockStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceProductStockStoreSuccessState(:final productStock) =>
              WorkspaceProductStockSuccessComponent(
                productStock: productStock,
                store: controller.store,
                onRecord: controller.record,
              ),
            WorkspaceProductStockStoreFailureState(:final failure) =>
              WorkspaceProductStockFailureComponent(
                failure: failure,
                onTryAgain: controller.init,
              ),
          };
        },
      ),
    );
  }
}
