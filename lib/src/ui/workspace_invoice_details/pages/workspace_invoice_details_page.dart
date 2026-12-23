import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_invoice_danfse/workspace_invoice_danfse_route.dart';
import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../components/workspace_invoice_details_failure_component.dart';
import '../components/workspace_invoice_details_success_component.dart';
import '../controllers/workspace_invoice_details_controller.dart';
import '../controllers/workspace_invoice_details_store.dart';

class WorkspaceInvoiceDetailsPage extends StatefulWidget {
  const WorkspaceInvoiceDetailsPage({
    super.key,
    required this.controller,
  });

  final WorkspaceInvoiceDetailsController controller;

  @override
  State<WorkspaceInvoiceDetailsPage> createState() =>
      _WorkspaceInvoiceDetailsPageState();
}

class _WorkspaceInvoiceDetailsPageState
    extends State<WorkspaceInvoiceDetailsPage> {
  WorkspaceInvoiceDetailsController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openFinancial() {
    context.goToRoute(
      WorkspaceShellRoute(
        workspaceId: controller.workspaceId,
        module: WorkspaceModuleEnum.invoices,
      ),
    );
  }

  void openDanfse() {
    context.goToRoute(
      WorkspaceInvoiceDanfseRoute(
        workspaceId: controller.workspaceId,
        invoiceId: controller.invoiceId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.back_to_financial,
          icon: const Icon(Icons.close),
          onPressed: openFinancial,
        ),
        title: Text(l10n.invoice),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return switch (controller.store.state) {
            WorkspaceInvoiceDetailsStoreInitialState() =>
              const SizedBox.shrink(),
            WorkspaceInvoiceDetailsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceInvoiceDetailsStoreSuccessState(:final invoice) =>
              WorkspaceInvoiceDetailsSuccessComponent(
                invoice: invoice,
                expandedEventIds: controller.store.expandedEventIds,
                onToggleEvent: controller.toggleEvent,
                onOpenDanfse: openDanfse,
              ),
            WorkspaceInvoiceDetailsStoreFailureState(:final failure) =>
              WorkspaceInvoiceDetailsFailureComponent(
                failure: failure,
                onTryAgain: controller.init,
              ),
          };
        },
      ),
    );
  }
}
