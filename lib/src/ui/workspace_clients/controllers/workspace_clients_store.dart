import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/client_entity.dart';

class WorkspaceClientsStore extends ChangeNotifier
    implements ValueListenable<WorkspaceClientsStoreState> {
  WorkspaceClientsStoreState _state = WorkspaceClientsStoreState.initial();

  WorkspaceClientsStoreState get state => _state;

  set state(WorkspaceClientsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceClientsStoreState get value => _state;
}

sealed class WorkspaceClientsStoreState {
  const WorkspaceClientsStoreState();

  factory WorkspaceClientsStoreState.initial() =
      WorkspaceClientsStoreInitialState;

  factory WorkspaceClientsStoreState.loading() =
      WorkspaceClientsStoreLoadingState;

  factory WorkspaceClientsStoreState.empty() = WorkspaceClientsStoreEmptyState;

  factory WorkspaceClientsStoreState.success(List<ClientEntity> clients) =
      WorkspaceClientsStoreSuccessState;

  factory WorkspaceClientsStoreState.failure(Failure failure) =
      WorkspaceClientsStoreFailureState;
}

class WorkspaceClientsStoreInitialState extends WorkspaceClientsStoreState {
  const WorkspaceClientsStoreInitialState();
}

class WorkspaceClientsStoreLoadingState extends WorkspaceClientsStoreState {
  const WorkspaceClientsStoreLoadingState();
}

class WorkspaceClientsStoreEmptyState extends WorkspaceClientsStoreState {
  const WorkspaceClientsStoreEmptyState();
}

class WorkspaceClientsStoreSuccessState extends WorkspaceClientsStoreState {
  const WorkspaceClientsStoreSuccessState(this.clients);

  final List<ClientEntity> clients;
}

class WorkspaceClientsStoreFailureState extends WorkspaceClientsStoreState {
  const WorkspaceClientsStoreFailureState(this.failure);

  final Failure failure;
}
