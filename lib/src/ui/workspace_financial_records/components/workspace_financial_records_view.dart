import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspace_financial_record_details/workspace_financial_record_details_route.dart';
import '../controllers/workspace_financial_records_controller.dart';
import '../controllers/workspace_financial_records_store.dart';
import 'new_financial_record_dialog.dart';
import 'workspace_financial_records_failure_component.dart';
import 'workspace_financial_records_success_component.dart';

/// The money in and out module: every record, issued invoices' included.
class WorkspaceFinancialRecordsView extends StatefulWidget {
  const WorkspaceFinancialRecordsView({
    super.key,
    required this.controller,
  });

  final WorkspaceFinancialRecordsController controller;

  @override
  State<WorkspaceFinancialRecordsView> createState() =>
      _WorkspaceFinancialRecordsViewState();
}

class _WorkspaceFinancialRecordsViewState
    extends State<WorkspaceFinancialRecordsView> {
  WorkspaceFinancialRecordsController get controller => widget.controller;

  WorkspaceFinancialRecordsStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  Future<void> addRecord() async {
    controller.prepareNewRecord();
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return NewFinancialRecordDialog(store: store);
      },
    );

    if (isConfirmed ?? false) {
      await controller.record();
    }
  }

  void openRecord(String recordId) {
    context.goToRoute(
      WorkspaceFinancialRecordDetailsRoute(
        workspaceId: controller.workspaceId,
        recordId: recordId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return switch (store.state) {
          WorkspaceFinancialRecordsStoreInitialState() =>
            const SizedBox.shrink(),
          WorkspaceFinancialRecordsStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          WorkspaceFinancialRecordsStoreSuccessState(:final summary) =>
            WorkspaceFinancialRecordsSuccessComponent(
              summary: summary,
              isSaving: store.isSaving,
              onAddRecord: addRecord,
              onOpenRecord: openRecord,
            ),
          WorkspaceFinancialRecordsStoreFailureState(:final failure) =>
            WorkspaceFinancialRecordsFailureComponent(
              failure: failure,
              onTryAgain: controller.loadSummary,
            ),
        };
      },
    );
  }
}
