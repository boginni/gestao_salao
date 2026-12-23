import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_invoice_details/workspace_invoice_details_route.dart';
import '../components/workspace_invoice_danfse_failure_component.dart';
import '../components/workspace_invoice_danfse_success_component.dart';
import '../controllers/workspace_invoice_danfse_controller.dart';
import '../controllers/workspace_invoice_danfse_store.dart';

class WorkspaceInvoiceDanfsePage extends StatefulWidget {
  const WorkspaceInvoiceDanfsePage({
    super.key,
    required this.controller,
  });

  final WorkspaceInvoiceDanfseController controller;

  @override
  State<WorkspaceInvoiceDanfsePage> createState() =>
      _WorkspaceInvoiceDanfsePageState();
}

class _WorkspaceInvoiceDanfsePageState
    extends State<WorkspaceInvoiceDanfsePage> {
  WorkspaceInvoiceDanfseController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openInvoice() {
    context.goToRoute(
      WorkspaceInvoiceDetailsRoute(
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
          tooltip: l10n.back_to_the_invoice,
          icon: const Icon(Icons.close),
          onPressed: openInvoice,
        ),
        title: Text(l10n.danfse),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return switch (controller.store.state) {
            WorkspaceInvoiceDanfseStoreInitialState() =>
              const SizedBox.shrink(),
            WorkspaceInvoiceDanfseStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceInvoiceDanfseStoreSuccessState(
              :final pdfBytes,
              :final invoiceNumber,
            ) =>
              WorkspaceInvoiceDanfseSuccessComponent(
                pdfBytes: pdfBytes,
                fileName: 'danfse-$invoiceNumber.pdf',
              ),
            WorkspaceInvoiceDanfseStoreFailureState(:final failure) =>
              WorkspaceInvoiceDanfseFailureComponent(
                failure: failure,
                onTryAgain: controller.init,
              ),
          };
        },
      ),
    );
  }
}
