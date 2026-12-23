import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

class WorkspaceInvoiceDanfseStore extends ChangeNotifier
    implements ValueListenable<WorkspaceInvoiceDanfseStoreState> {
  WorkspaceInvoiceDanfseStoreState _state =
      WorkspaceInvoiceDanfseStoreState.initial();

  WorkspaceInvoiceDanfseStoreState get state => _state;

  set state(WorkspaceInvoiceDanfseStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceInvoiceDanfseStoreState get value => _state;
}

sealed class WorkspaceInvoiceDanfseStoreState {
  const WorkspaceInvoiceDanfseStoreState();

  factory WorkspaceInvoiceDanfseStoreState.initial() =
      WorkspaceInvoiceDanfseStoreInitialState;

  factory WorkspaceInvoiceDanfseStoreState.loading() =
      WorkspaceInvoiceDanfseStoreLoadingState;

  factory WorkspaceInvoiceDanfseStoreState.success({
    required Uint8List pdfBytes,
    required int invoiceNumber,
  }) = WorkspaceInvoiceDanfseStoreSuccessState;

  factory WorkspaceInvoiceDanfseStoreState.failure(Failure failure) =
      WorkspaceInvoiceDanfseStoreFailureState;
}

class WorkspaceInvoiceDanfseStoreInitialState
    extends WorkspaceInvoiceDanfseStoreState {
  const WorkspaceInvoiceDanfseStoreInitialState();
}

class WorkspaceInvoiceDanfseStoreLoadingState
    extends WorkspaceInvoiceDanfseStoreState {
  const WorkspaceInvoiceDanfseStoreLoadingState();
}

class WorkspaceInvoiceDanfseStoreSuccessState
    extends WorkspaceInvoiceDanfseStoreState {
  const WorkspaceInvoiceDanfseStoreSuccessState({
    required this.pdfBytes,
    required this.invoiceNumber,
  });

  final Uint8List pdfBytes;

  /// For the file name when it is shared or saved.
  final int invoiceNumber;
}

class WorkspaceInvoiceDanfseStoreFailureState
    extends WorkspaceInvoiceDanfseStoreState {
  const WorkspaceInvoiceDanfseStoreFailureState(this.failure);

  final Failure failure;
}
