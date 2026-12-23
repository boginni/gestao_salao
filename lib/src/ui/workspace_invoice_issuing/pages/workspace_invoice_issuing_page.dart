import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_invoice_details/workspace_invoice_details_route.dart';
import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../components/workspace_invoice_issuing_failure_component.dart';
import '../components/workspace_invoice_issuing_form_component.dart';
import '../components/workspace_invoice_issuing_random_fill_button.dart';
import '../controllers/workspace_invoice_issuing_controller.dart';
import '../controllers/workspace_invoice_issuing_store.dart';

class WorkspaceInvoiceIssuingPage extends StatefulWidget {
  const WorkspaceInvoiceIssuingPage({
    super.key,
    required this.controller,
  });

  final WorkspaceInvoiceIssuingController controller;

  @override
  State<WorkspaceInvoiceIssuingPage> createState() =>
      _WorkspaceInvoiceIssuingPageState();
}

class _WorkspaceInvoiceIssuingPageState
    extends State<WorkspaceInvoiceIssuingPage> {
  WorkspaceInvoiceIssuingController get controller => widget.controller;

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

  void openInvoice(String invoiceId) {
    context.goToRoute(
      WorkspaceInvoiceDetailsRoute(
        workspaceId: controller.workspaceId,
        invoiceId: invoiceId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        actions: [
          WorkspaceInvoiceIssuingRandomFillButton(store: controller.store),
        ],
        leading: IconButton(
          tooltip: l10n.back_to_financial,
          icon: const Icon(Icons.close),
          onPressed: openFinancial,
        ),
        title: Text(l10n.issue_invoice),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return switch (controller.store.state) {
            WorkspaceInvoiceIssuingStoreInitialState() =>
              const SizedBox.shrink(),
            WorkspaceInvoiceIssuingStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceInvoiceIssuingStoreSuccessState(:final options) =>
              WorkspaceInvoiceIssuingFormComponent(
                store: controller.store,
                options: options,
                onIssue: () => controller.issue(onIssued: openInvoice),
              ),
            WorkspaceInvoiceIssuingStoreFailureState(:final failure) =>
              WorkspaceInvoiceIssuingFailureComponent(
                failure: failure,
                onTryAgain: controller.init,
              ),
          };
        },
      ),
    );
  }
}
