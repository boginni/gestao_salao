import '../../../domain/failures/financial_record_not_found_failure.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/financial_record_repository.dart';
import 'workspace_financial_record_details_store.dart';

class WorkspaceFinancialRecordDetailsController {
  const WorkspaceFinancialRecordDetailsController(
    this.repository, {
    required this.store,
    required this.workspaceId,
    required this.recordId,
  });

  final FinancialRecordRepository repository;

  final WorkspaceFinancialRecordDetailsStore store;

  final String? workspaceId;

  final String? recordId;

  /// Loads again on every visit, keeping what is shown meanwhile.
  Future<void> init() async {
    final hasWorkspaceId = workspaceId?.isNotEmpty ?? false;
    final hasRecordId = recordId?.isNotEmpty ?? false;
    final hasValidParams = hasWorkspaceId && hasRecordId;

    if (hasValidParams == false) {
      store.state = WorkspaceFinancialRecordDetailsStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    final isNothingShown =
        store.state is! WorkspaceFinancialRecordDetailsStoreSuccessState;

    if (isNothingShown) {
      store.state = WorkspaceFinancialRecordDetailsStoreState.loading();
    }

    final result = await repository.findById(
      workspaceId ?? '',
      recordId ?? '',
    );

    if (result.isFailure) {
      store.state = WorkspaceFinancialRecordDetailsStoreState.failure(
        result.failure,
      );

      final isExpected =
          result.failure is FinancialRecordNotFoundFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    store.state = WorkspaceFinancialRecordDetailsStoreState.success(
      result.success,
    );
  }
}
