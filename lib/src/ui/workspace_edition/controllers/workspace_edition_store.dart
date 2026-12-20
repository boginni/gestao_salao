import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class WorkspaceEditionStore extends ChangeNotifier
    implements ValueListenable<WorkspaceEditionStoreState> {
  WorkspaceEditionStoreState _state = WorkspaceEditionStoreState.initial();

  WorkspaceEditionStoreState get state => _state;

  set state(WorkspaceEditionStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceEditionStoreState get value => _state;

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();

  final addressController = TextEditingController();

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  bool _hasSavingFailed = false;

  bool get hasSavingFailed => _hasSavingFailed;

  set hasSavingFailed(bool value) {
    _hasSavingFailed = value;
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    super.dispose();
  }
}

/// The form's values live in the store's text controllers, filled on load.
sealed class WorkspaceEditionStoreState {
  const WorkspaceEditionStoreState();

  factory WorkspaceEditionStoreState.initial() =
      WorkspaceEditionStoreInitialState;

  factory WorkspaceEditionStoreState.loading() =
      WorkspaceEditionStoreLoadingState;

  factory WorkspaceEditionStoreState.success() =
      WorkspaceEditionStoreSuccessState;

  factory WorkspaceEditionStoreState.failure(Failure failure) =
      WorkspaceEditionStoreFailureState;
}

class WorkspaceEditionStoreInitialState extends WorkspaceEditionStoreState {
  const WorkspaceEditionStoreInitialState();
}

class WorkspaceEditionStoreLoadingState extends WorkspaceEditionStoreState {
  const WorkspaceEditionStoreLoadingState();
}

class WorkspaceEditionStoreSuccessState extends WorkspaceEditionStoreState {
  const WorkspaceEditionStoreSuccessState();
}

class WorkspaceEditionStoreFailureState extends WorkspaceEditionStoreState {
  const WorkspaceEditionStoreFailureState(this.failure);

  final Failure failure;
}
