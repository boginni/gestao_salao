import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/session_entity.dart';

/// A client's history section: their sessions, the newest first. Kept per
/// client, like the client page's store.
class ClientSessionsStore extends ChangeNotifier
    implements ValueListenable<ClientSessionsStoreState> {
  ClientSessionsStoreState _state = ClientSessionsStoreState.initial();

  ClientSessionsStoreState get state => _state;

  set state(ClientSessionsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  ClientSessionsStoreState get value => _state;

  bool _isCreating = false;

  bool get isCreating => _isCreating;

  set isCreating(bool value) {
    _isCreating = value;
    notifyListeners();
  }

  Failure? _creationFailure;

  /// Why the last new session failed, shown above the list.
  Failure? get creationFailure => _creationFailure;

  set creationFailure(Failure? value) {
    _creationFailure = value;
    notifyListeners();
  }
}

sealed class ClientSessionsStoreState {
  const ClientSessionsStoreState();

  factory ClientSessionsStoreState.initial() = ClientSessionsStoreInitialState;

  factory ClientSessionsStoreState.loading() = ClientSessionsStoreLoadingState;

  factory ClientSessionsStoreState.success(List<SessionEntity> sessions) =
      ClientSessionsStoreSuccessState;

  factory ClientSessionsStoreState.failure(Failure failure) =
      ClientSessionsStoreFailureState;
}

class ClientSessionsStoreInitialState extends ClientSessionsStoreState {
  const ClientSessionsStoreInitialState();
}

class ClientSessionsStoreLoadingState extends ClientSessionsStoreState {
  const ClientSessionsStoreLoadingState();
}

class ClientSessionsStoreSuccessState extends ClientSessionsStoreState {
  const ClientSessionsStoreSuccessState(this.sessions);

  final List<SessionEntity> sessions;
}

class ClientSessionsStoreFailureState extends ClientSessionsStoreState {
  const ClientSessionsStoreFailureState(this.failure);

  final Failure failure;
}
