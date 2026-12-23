import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/financial_record_direction_enum.dart';
import '../../../domain/dto/entities/financial_summary_entity.dart';

class WorkspaceFinancialRecordsStore extends ChangeNotifier
    implements ValueListenable<WorkspaceFinancialRecordsStoreState> {
  WorkspaceFinancialRecordsStoreState _state =
      WorkspaceFinancialRecordsStoreState.initial();

  WorkspaceFinancialRecordsStoreState get state => _state;

  set state(WorkspaceFinancialRecordsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceFinancialRecordsStoreState get value => _state;

  /// The new record dialog's form.
  final formKey = GlobalKey<FormState>();

  final amountController = TextEditingController();

  final descriptionController = TextEditingController();

  FinancialRecordDirectionEnum _direction =
      FinancialRecordDirectionEnum.incoming;

  FinancialRecordDirectionEnum get direction => _direction;

  set direction(FinancialRecordDirectionEnum value) {
    _direction = value;
    notifyListeners();
  }

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}

sealed class WorkspaceFinancialRecordsStoreState {
  const WorkspaceFinancialRecordsStoreState();

  factory WorkspaceFinancialRecordsStoreState.initial() =
      WorkspaceFinancialRecordsStoreInitialState;

  factory WorkspaceFinancialRecordsStoreState.loading() =
      WorkspaceFinancialRecordsStoreLoadingState;

  factory WorkspaceFinancialRecordsStoreState.success(
    FinancialSummaryEntity summary,
  ) = WorkspaceFinancialRecordsStoreSuccessState;

  factory WorkspaceFinancialRecordsStoreState.failure(Failure failure) =
      WorkspaceFinancialRecordsStoreFailureState;
}

class WorkspaceFinancialRecordsStoreInitialState
    extends WorkspaceFinancialRecordsStoreState {
  const WorkspaceFinancialRecordsStoreInitialState();
}

class WorkspaceFinancialRecordsStoreLoadingState
    extends WorkspaceFinancialRecordsStoreState {
  const WorkspaceFinancialRecordsStoreLoadingState();
}

class WorkspaceFinancialRecordsStoreSuccessState
    extends WorkspaceFinancialRecordsStoreState {
  const WorkspaceFinancialRecordsStoreSuccessState(this.summary);

  final FinancialSummaryEntity summary;
}

class WorkspaceFinancialRecordsStoreFailureState
    extends WorkspaceFinancialRecordsStoreState {
  const WorkspaceFinancialRecordsStoreFailureState(this.failure);

  final Failure failure;
}
