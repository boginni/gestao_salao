import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/workspace_entity.dart';

class WorkspaceDetailsStore extends ChangeNotifier
    implements ValueListenable<WorkspaceDetailsStoreState> {
  WorkspaceDetailsStoreState _state = WorkspaceDetailsStoreState.initial();

  WorkspaceDetailsStoreState get state => _state;

  set state(WorkspaceDetailsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceDetailsStoreState get value => _state;

  bool _isDeleting = false;

  bool get isDeleting => _isDeleting;

  set isDeleting(bool value) {
    _isDeleting = value;
    notifyListeners();
  }

  Failure? _deletionFailure;

  /// Why the last try to delete failed, shown under the details.
  Failure? get deletionFailure => _deletionFailure;

  set deletionFailure(Failure? value) {
    _deletionFailure = value;
    notifyListeners();
  }
}

sealed class WorkspaceDetailsStoreState {
  const WorkspaceDetailsStoreState();

  factory WorkspaceDetailsStoreState.initial() =
      WorkspaceDetailsStoreInitialState;

  factory WorkspaceDetailsStoreState.loading() =
      WorkspaceDetailsStoreLoadingState;

  factory WorkspaceDetailsStoreState.success(WorkspaceEntity workspace) =
      WorkspaceDetailsStoreSuccessState;

  factory WorkspaceDetailsStoreState.failure(Failure failure) =
      WorkspaceDetailsStoreFailureState;
}

class WorkspaceDetailsStoreInitialState extends WorkspaceDetailsStoreState {
  const WorkspaceDetailsStoreInitialState();
}

class WorkspaceDetailsStoreLoadingState extends WorkspaceDetailsStoreState {
  const WorkspaceDetailsStoreLoadingState();
}

class WorkspaceDetailsStoreSuccessState extends WorkspaceDetailsStoreState {
  const WorkspaceDetailsStoreSuccessState(this.workspace);

  final WorkspaceEntity workspace;
}

class WorkspaceDetailsStoreFailureState extends WorkspaceDetailsStoreState {
  const WorkspaceDetailsStoreFailureState(this.failure);

  final Failure failure;
}
