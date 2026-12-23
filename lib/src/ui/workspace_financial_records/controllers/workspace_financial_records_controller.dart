import '../../../domain/dto/entities/financial_record_direction_enum.dart';
import '../../../domain/dto/params/financial_record_params.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/logic/money_format.dart';
import '../../../domain/repositories/financial_record_repository.dart';
import 'workspace_financial_records_store.dart';

class WorkspaceFinancialRecordsController {
  const WorkspaceFinancialRecordsController(
    this.repository, {
    required this.store,
    required this.workspaceId,
    this.moneyFormat = const MoneyFormat(),
  });

  final FinancialRecordRepository repository;

  final WorkspaceFinancialRecordsStore store;

  final String workspaceId;

  final MoneyFormat moneyFormat;

  Future<void> init() => loadSummary();

  /// A worker opening the module is expected, so being denied isn't
  /// reported as an error. What is already shown stays on screen while it
  /// loads again.
  Future<void> loadSummary() async {
    final isNothingShown =
        store.state is! WorkspaceFinancialRecordsStoreSuccessState;

    if (isNothingShown) {
      store.state = WorkspaceFinancialRecordsStoreState.loading();
    }

    final result = await repository.findSummary(workspaceId);

    if (result.isFailure) {
      store.state = WorkspaceFinancialRecordsStoreState.failure(
        result.failure,
      );

      final isAccessDenied = result.failure is WorkspaceAccessDeniedFailure;

      if (isAccessDenied) {
        return;
      }

      result.failure.throwError();
    }

    store.state = WorkspaceFinancialRecordsStoreState.success(result.success);
  }

  /// A new record starts as money in, with nothing typed.
  void prepareNewRecord() {
    store.direction = FinancialRecordDirectionEnum.incoming;
    store.amountController.clear();
    store.descriptionController.clear();
  }

  Future<void> record() async {
    if (store.isSaving) {
      return;
    }

    store.isSaving = true;
    final result = await repository.record(
      workspaceId,
      FinancialRecordParams(
        direction: store.direction,
        amountCents: moneyFormat.parseCents(store.amountController.text),
        description: store.descriptionController.text,
      ),
    );

    store.isSaving = false;

    if (result.isFailure) {
      result.failure.throwError();
    }

    await loadSummary();
  }
}
