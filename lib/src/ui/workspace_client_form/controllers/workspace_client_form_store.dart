import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class WorkspaceClientFormStore extends ChangeNotifier
    implements ValueListenable<WorkspaceClientFormStoreState> {
  WorkspaceClientFormStoreState _state =
      WorkspaceClientFormStoreState.initial();

  WorkspaceClientFormStoreState get state => _state;

  set state(WorkspaceClientFormStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceClientFormStoreState get value => _state;

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();

  final cpfController = TextEditingController();

  final emailController = TextEditingController();

  final phoneController = TextEditingController();

  List<TextEditingController> get textControllers => [
    nameController,
    cpfController,
    emailController,
    phoneController,
  ];

  bool _isSaving = false;

  /// Saving or deleting.
  bool get isSaving => _isSaving;

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  Failure? _savingFailure;

  /// Why the last save or deletion failed, shown above the save button.
  Failure? get savingFailure => _savingFailure;

  set savingFailure(Failure? value) {
    _savingFailure = value;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final textController in textControllers) {
      textController.dispose();
    }

    super.dispose();
  }
}

/// The form's values live in the store's fields, filled on load when editing.
sealed class WorkspaceClientFormStoreState {
  const WorkspaceClientFormStoreState();

  factory WorkspaceClientFormStoreState.initial() =
      WorkspaceClientFormStoreInitialState;

  factory WorkspaceClientFormStoreState.loading() =
      WorkspaceClientFormStoreLoadingState;

  factory WorkspaceClientFormStoreState.success() =
      WorkspaceClientFormStoreSuccessState;

  factory WorkspaceClientFormStoreState.failure(Failure failure) =
      WorkspaceClientFormStoreFailureState;
}

class WorkspaceClientFormStoreInitialState
    extends WorkspaceClientFormStoreState {
  const WorkspaceClientFormStoreInitialState();
}

class WorkspaceClientFormStoreLoadingState
    extends WorkspaceClientFormStoreState {
  const WorkspaceClientFormStoreLoadingState();
}

/// The form is shown.
class WorkspaceClientFormStoreSuccessState
    extends WorkspaceClientFormStoreState {
  const WorkspaceClientFormStoreSuccessState();
}

class WorkspaceClientFormStoreFailureState
    extends WorkspaceClientFormStoreState {
  const WorkspaceClientFormStoreFailureState(this.failure);

  final Failure failure;
}
