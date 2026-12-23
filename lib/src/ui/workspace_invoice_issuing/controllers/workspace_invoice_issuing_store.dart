import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../entities/invoice_issuing_options_entity.dart';

class WorkspaceInvoiceIssuingStore extends ChangeNotifier
    implements ValueListenable<WorkspaceInvoiceIssuingStoreState> {
  WorkspaceInvoiceIssuingStoreState _state =
      WorkspaceInvoiceIssuingStoreState.initial();

  WorkspaceInvoiceIssuingStoreState get state => _state;

  set state(WorkspaceInvoiceIssuingStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceInvoiceIssuingStoreState get value => _state;

  final formKey = GlobalKey<FormState>();

  String? _legalEntityId;

  String? get legalEntityId => _legalEntityId;

  set legalEntityId(String? value) {
    _legalEntityId = value;
    notifyListeners();
  }

  String? _clientId;

  String? get clientId => _clientId;

  set clientId(String? value) {
    _clientId = value;
    notifyListeners();
  }

  String? _serviceId;

  String? get serviceId => _serviceId;

  set serviceId(String? value) {
    _serviceId = value;
    notifyListeners();
  }

  bool _isIssuing = false;

  bool get isIssuing => _isIssuing;

  set isIssuing(bool value) {
    _isIssuing = value;
    notifyListeners();
  }

  Failure? _issuingFailure;

  /// Why the last request was refused, shown above the issue button. An
  /// invoice the authority rejected isn't one: it opens with its history.
  Failure? get issuingFailure => _issuingFailure;

  set issuingFailure(Failure? value) {
    _issuingFailure = value;
    notifyListeners();
  }
}

sealed class WorkspaceInvoiceIssuingStoreState {
  const WorkspaceInvoiceIssuingStoreState();

  factory WorkspaceInvoiceIssuingStoreState.initial() =
      WorkspaceInvoiceIssuingStoreInitialState;

  factory WorkspaceInvoiceIssuingStoreState.loading() =
      WorkspaceInvoiceIssuingStoreLoadingState;

  factory WorkspaceInvoiceIssuingStoreState.success(
    InvoiceIssuingOptionsEntity options,
  ) = WorkspaceInvoiceIssuingStoreSuccessState;

  factory WorkspaceInvoiceIssuingStoreState.failure(Failure failure) =
      WorkspaceInvoiceIssuingStoreFailureState;
}

class WorkspaceInvoiceIssuingStoreInitialState
    extends WorkspaceInvoiceIssuingStoreState {
  const WorkspaceInvoiceIssuingStoreInitialState();
}

class WorkspaceInvoiceIssuingStoreLoadingState
    extends WorkspaceInvoiceIssuingStoreState {
  const WorkspaceInvoiceIssuingStoreLoadingState();
}

/// The form is shown.
class WorkspaceInvoiceIssuingStoreSuccessState
    extends WorkspaceInvoiceIssuingStoreState {
  const WorkspaceInvoiceIssuingStoreSuccessState(this.options);

  final InvoiceIssuingOptionsEntity options;
}

class WorkspaceInvoiceIssuingStoreFailureState
    extends WorkspaceInvoiceIssuingStoreState {
  const WorkspaceInvoiceIssuingStoreFailureState(this.failure);

  final Failure failure;
}
