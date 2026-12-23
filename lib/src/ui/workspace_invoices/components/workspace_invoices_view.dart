import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/invoice_summary_entity.dart';
import '../../workspace_invoice_details/workspace_invoice_details_route.dart';
import '../../workspace_invoice_issuing/workspace_invoice_issuing_route.dart';
import '../controllers/workspace_invoices_controller.dart';
import '../controllers/workspace_invoices_store.dart';
import 'workspace_invoices_empty_component.dart';
import 'workspace_invoices_failure_component.dart';
import 'workspace_invoices_success_component.dart';

/// The financial module.
class WorkspaceInvoicesView extends StatefulWidget {
  const WorkspaceInvoicesView({
    super.key,
    required this.controller,
  });

  final WorkspaceInvoicesController controller;

  @override
  State<WorkspaceInvoicesView> createState() => _WorkspaceInvoicesViewState();
}

class _WorkspaceInvoicesViewState extends State<WorkspaceInvoicesView> {
  WorkspaceInvoicesController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openIssuing() {
    context.goToRoute(
      WorkspaceInvoiceIssuingRoute(workspaceId: controller.workspaceId),
    );
  }

  void openDetails(InvoiceSummaryEntity invoice) {
    context.goToRoute(
      WorkspaceInvoiceDetailsRoute(
        workspaceId: controller.workspaceId,
        invoiceId: invoice.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller.store,
      builder: (context, child) {
        return switch (controller.store.state) {
          WorkspaceInvoicesStoreInitialState() => const SizedBox.shrink(),
          WorkspaceInvoicesStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          WorkspaceInvoicesStoreEmptyState() => WorkspaceInvoicesEmptyComponent(
            onIssue: openIssuing,
          ),
          WorkspaceInvoicesStoreSuccessState(:final invoices) =>
            WorkspaceInvoicesSuccessComponent(
              invoices: invoices,
              onIssue: openIssuing,
              onOpen: openDetails,
            ),
          WorkspaceInvoicesStoreFailureState(:final failure) =>
            WorkspaceInvoicesFailureComponent(
              failure: failure,
              onTryAgain: controller.loadInvoices,
            ),
        };
      },
    );
  }
}
