import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/financial_record_entity.dart';

class WorkspaceFinancialRecordDetailsStore extends ChangeNotifier
    implements ValueListenable<WorkspaceFinancialRecordDetailsStoreState> {
  WorkspaceFinancialRecordDetailsStoreState _state =
      WorkspaceFinancialRecordDetailsStoreState.initial();

  WorkspaceFinancialRecordDetailsStoreState get state => _state;

  set state(WorkspaceFinancialRecordDetailsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceFinancialRecordDetailsStoreState get value => _state;
}

sealed class WorkspaceFinancialRecordDetailsStoreState {
  const WorkspaceFinancialRecordDetailsStoreState();

  factory WorkspaceFinancialRecordDetailsStoreState.initial() =
      WorkspaceFinancialRecordDetailsStoreInitialState;

  factory WorkspaceFinancialRecordDetailsStoreState.loading() =
      WorkspaceFinancialRecordDetailsStoreLoadingState;

  factory WorkspaceFinancialRecordDetailsStoreState.success(
    FinancialRecordEntity record,
  ) = WorkspaceFinancialRecordDetailsStoreSuccessState;

  factory WorkspaceFinancialRecordDetailsStoreState.failure(Failure failure) =
      WorkspaceFinancialRecordDetailsStoreFailureState;
}

class WorkspaceFinancialRecordDetailsStoreInitialState
    extends WorkspaceFinancialRecordDetailsStoreState {
  const WorkspaceFinancialRecordDetailsStoreInitialState();
}

class WorkspaceFinancialRecordDetailsStoreLoadingState
    extends WorkspaceFinancialRecordDetailsStoreState {
  const WorkspaceFinancialRecordDetailsStoreLoadingState();
}

class WorkspaceFinancialRecordDetailsStoreSuccessState
    extends WorkspaceFinancialRecordDetailsStoreState {
  const WorkspaceFinancialRecordDetailsStoreSuccessState(this.record);

  final FinancialRecordEntity record;
}

class WorkspaceFinancialRecordDetailsStoreFailureState
    extends WorkspaceFinancialRecordDetailsStoreState {
  const WorkspaceFinancialRecordDetailsStoreFailureState(this.failure);

  final Failure failure;
}
