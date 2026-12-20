import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/foundation.dart';

class SavedAccountsStore extends ChangeNotifier
    implements ValueListenable<SavedAccountsStoreState> {
  SavedAccountsStoreState _state = SavedAccountsStoreState.initial();

  SavedAccountsStoreState get state => _state;

  set state(SavedAccountsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  SavedAccountsStoreState get value => _state;

  bool _isSwitching = false;

  /// Switching restarts the app; until then the list can't be used again.
  bool get isSwitching => _isSwitching;

  set isSwitching(bool value) {
    _isSwitching = value;
    notifyListeners();
  }
}

sealed class SavedAccountsStoreState {
  const SavedAccountsStoreState();

  factory SavedAccountsStoreState.initial() = SavedAccountsStoreInitialState;

  factory SavedAccountsStoreState.success(AuthAccountsEntity accounts) =
      SavedAccountsStoreSuccessState;

  factory SavedAccountsStoreState.failure(Failure failure) =
      SavedAccountsStoreFailureState;
}

class SavedAccountsStoreInitialState extends SavedAccountsStoreState {
  const SavedAccountsStoreInitialState();
}

class SavedAccountsStoreSuccessState extends SavedAccountsStoreState {
  const SavedAccountsStoreSuccessState(this.accounts);

  final AuthAccountsEntity accounts;
}

class SavedAccountsStoreFailureState extends SavedAccountsStoreState {
  const SavedAccountsStoreFailureState(this.failure);

  final Failure failure;
}
