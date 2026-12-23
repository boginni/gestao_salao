import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/dto/entities/session_entity.dart';

class WorkspaceSessionStore extends ChangeNotifier
    implements ValueListenable<WorkspaceSessionStoreState> {
  WorkspaceSessionStoreState _state = WorkspaceSessionStoreState.initial();

  WorkspaceSessionStoreState get state => _state;

  set state(WorkspaceSessionStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceSessionStoreState get value => _state;

  final observationsController = TextEditingController();

  final newItemNameController = TextEditingController();

  /// In the chosen item's measure, as typed.
  final newItemQuantityController = TextEditingController();

  final newItemObservationsController = TextEditingController();

  String _newItemCatalogItemId = '';

  /// Empty for free text.
  String get newItemCatalogItemId => _newItemCatalogItemId;

  set newItemCatalogItemId(String value) {
    _newItemCatalogItemId = value;
    notifyListeners();
  }

  bool _isNewItemTakenFromStock = false;

  bool get isNewItemTakenFromStock => _isNewItemTakenFromStock;

  set isNewItemTakenFromStock(bool value) {
    _isNewItemTakenFromStock = value;
    notifyListeners();
  }

  bool _isSaving = false;

  /// Changing the state, the notes or the items.
  bool get isSaving => _isSaving;

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  Failure? _savingFailure;

  /// Why the last change failed, shown under the header.
  Failure? get savingFailure => _savingFailure;

  set savingFailure(Failure? value) {
    _savingFailure = value;
    notifyListeners();
  }

  @override
  void dispose() {
    observationsController.dispose();
    newItemNameController.dispose();
    newItemQuantityController.dispose();
    newItemObservationsController.dispose();
    super.dispose();
  }
}

sealed class WorkspaceSessionStoreState {
  const WorkspaceSessionStoreState();

  factory WorkspaceSessionStoreState.initial() =
      WorkspaceSessionStoreInitialState;

  factory WorkspaceSessionStoreState.loading() =
      WorkspaceSessionStoreLoadingState;

  /// [catalogItems] are what an item can be picked from.
  factory WorkspaceSessionStoreState.success(
    SessionEntity session,
    List<CatalogItemEntity> catalogItems,
  ) = WorkspaceSessionStoreSuccessState;

  factory WorkspaceSessionStoreState.failure(Failure failure) =
      WorkspaceSessionStoreFailureState;
}

class WorkspaceSessionStoreInitialState extends WorkspaceSessionStoreState {
  const WorkspaceSessionStoreInitialState();
}

class WorkspaceSessionStoreLoadingState extends WorkspaceSessionStoreState {
  const WorkspaceSessionStoreLoadingState();
}

class WorkspaceSessionStoreSuccessState extends WorkspaceSessionStoreState {
  const WorkspaceSessionStoreSuccessState(this.session, this.catalogItems);

  final SessionEntity session;

  final List<CatalogItemEntity> catalogItems;
}

class WorkspaceSessionStoreFailureState extends WorkspaceSessionStoreState {
  const WorkspaceSessionStoreFailureState(this.failure);

  final Failure failure;
}
