import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/invoice_summary_entity.dart';

class WorkspaceInvoicesStore extends ChangeNotifier
    implements ValueListenable<WorkspaceInvoicesStoreState> {
  WorkspaceInvoicesStoreState _state = WorkspaceInvoicesStoreState.initial();

  WorkspaceInvoicesStoreState get state => _state;

  set state(WorkspaceInvoicesStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceInvoicesStoreState get value => _state;
}

sealed class WorkspaceInvoicesStoreState {
  const WorkspaceInvoicesStoreState();

  factory WorkspaceInvoicesStoreState.initial() =
      WorkspaceInvoicesStoreInitialState;

  factory WorkspaceInvoicesStoreState.loading() =
      WorkspaceInvoicesStoreLoadingState;

  factory WorkspaceInvoicesStoreState.empty() =
      WorkspaceInvoicesStoreEmptyState;

  factory WorkspaceInvoicesStoreState.success(
    List<InvoiceSummaryEntity> invoices,
  ) = WorkspaceInvoicesStoreSuccessState;

  factory WorkspaceInvoicesStoreState.failure(Failure failure) =
      WorkspaceInvoicesStoreFailureState;
}

class WorkspaceInvoicesStoreInitialState extends WorkspaceInvoicesStoreState {
  const WorkspaceInvoicesStoreInitialState();
}

class WorkspaceInvoicesStoreLoadingState extends WorkspaceInvoicesStoreState {
  const WorkspaceInvoicesStoreLoadingState();
}

class WorkspaceInvoicesStoreEmptyState extends WorkspaceInvoicesStoreState {
  const WorkspaceInvoicesStoreEmptyState();
}

class WorkspaceInvoicesStoreSuccessState extends WorkspaceInvoicesStoreState {
  const WorkspaceInvoicesStoreSuccessState(this.invoices);

  final List<InvoiceSummaryEntity> invoices;
}

class WorkspaceInvoicesStoreFailureState extends WorkspaceInvoicesStoreState {
  const WorkspaceInvoicesStoreFailureState(this.failure);

  final Failure failure;
}
