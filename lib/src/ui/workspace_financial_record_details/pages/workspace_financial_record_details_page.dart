import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_invoice_details/workspace_invoice_details_route.dart';
import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../components/workspace_financial_record_details_failure_component.dart';
import '../components/workspace_financial_record_details_success_component.dart';
import '../controllers/workspace_financial_record_details_controller.dart';
import '../controllers/workspace_financial_record_details_store.dart';

class WorkspaceFinancialRecordDetailsPage extends StatefulWidget {
  const WorkspaceFinancialRecordDetailsPage({
    super.key,
    required this.controller,
  });

  final WorkspaceFinancialRecordDetailsController controller;

  @override
  State<WorkspaceFinancialRecordDetailsPage> createState() =>
      _WorkspaceFinancialRecordDetailsPageState();
}

class _WorkspaceFinancialRecordDetailsPageState
    extends State<WorkspaceFinancialRecordDetailsPage> {
  WorkspaceFinancialRecordDetailsController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openMoneyInAndOut() {
    context.goToRoute(
      WorkspaceShellRoute(
        workspaceId: controller.workspaceId,
        module: WorkspaceModuleEnum.financialRecords,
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
        leading: IconButton(
          tooltip: l10n.back_to_money_in_and_out,
          icon: const Icon(Icons.close),
          onPressed: openMoneyInAndOut,
        ),
        title: Text(l10n.financial_record),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return switch (controller.store.state) {
            WorkspaceFinancialRecordDetailsStoreInitialState() =>
              const SizedBox.shrink(),
            WorkspaceFinancialRecordDetailsStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspaceFinancialRecordDetailsStoreSuccessState(:final record) =>
              WorkspaceFinancialRecordDetailsSuccessComponent(
                record: record,
                onOpenInvoice: () => openInvoice(record.invoiceId),
              ),
            WorkspaceFinancialRecordDetailsStoreFailureState(:final failure) =>
              WorkspaceFinancialRecordDetailsFailureComponent(
                failure: failure,
                onTryAgain: controller.init,
              ),
          };
        },
      ),
    );
  }
}
