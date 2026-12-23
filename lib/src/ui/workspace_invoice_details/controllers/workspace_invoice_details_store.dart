import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/invoice_entity.dart';

class WorkspaceInvoiceDetailsStore extends ChangeNotifier
    implements ValueListenable<WorkspaceInvoiceDetailsStoreState> {
  WorkspaceInvoiceDetailsStoreState _state =
      WorkspaceInvoiceDetailsStoreState.initial();

  WorkspaceInvoiceDetailsStoreState get state => _state;

  set state(WorkspaceInvoiceDetailsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceInvoiceDetailsStoreState get value => _state;

  Set<String> _expandedEventIds = const {};

  /// The events whose data copy and raw exchange are open.
  Set<String> get expandedEventIds => _expandedEventIds;

  set expandedEventIds(Set<String> value) {
    _expandedEventIds = value;
    notifyListeners();
  }
}

sealed class WorkspaceInvoiceDetailsStoreState {
  const WorkspaceInvoiceDetailsStoreState();

  factory WorkspaceInvoiceDetailsStoreState.initial() =
      WorkspaceInvoiceDetailsStoreInitialState;

  factory WorkspaceInvoiceDetailsStoreState.loading() =
      WorkspaceInvoiceDetailsStoreLoadingState;

  factory WorkspaceInvoiceDetailsStoreState.success(InvoiceEntity invoice) =
      WorkspaceInvoiceDetailsStoreSuccessState;

  factory WorkspaceInvoiceDetailsStoreState.failure(Failure failure) =
      WorkspaceInvoiceDetailsStoreFailureState;
}

class WorkspaceInvoiceDetailsStoreInitialState
    extends WorkspaceInvoiceDetailsStoreState {
  const WorkspaceInvoiceDetailsStoreInitialState();
}

class WorkspaceInvoiceDetailsStoreLoadingState
    extends WorkspaceInvoiceDetailsStoreState {
  const WorkspaceInvoiceDetailsStoreLoadingState();
}

class WorkspaceInvoiceDetailsStoreSuccessState
    extends WorkspaceInvoiceDetailsStoreState {
  const WorkspaceInvoiceDetailsStoreSuccessState(this.invoice);

  final InvoiceEntity invoice;
}

class WorkspaceInvoiceDetailsStoreFailureState
    extends WorkspaceInvoiceDetailsStoreState {
  const WorkspaceInvoiceDetailsStoreFailureState(this.failure);

  final Failure failure;
}
