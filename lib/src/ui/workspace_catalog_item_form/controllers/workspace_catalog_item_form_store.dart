import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/dto/entities/measure_type_enum.dart';

class WorkspaceCatalogItemFormStore extends ChangeNotifier
    implements ValueListenable<WorkspaceCatalogItemFormStoreState> {
  WorkspaceCatalogItemFormStoreState _state =
      WorkspaceCatalogItemFormStoreState.initial();

  WorkspaceCatalogItemFormStoreState get state => _state;

  set state(WorkspaceCatalogItemFormStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceCatalogItemFormStoreState get value => _state;

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();

  final descriptionController = TextEditingController();

  /// As typed, `80,50`; saved as cents.
  final priceController = TextEditingController();

  /// How much of the measure one package holds, as typed.
  final contentAmountController = TextEditingController(text: '1');

  List<TextEditingController> get textControllers => [
    nameController,
    descriptionController,
    priceController,
    contentAmountController,
  ];

  MeasureTypeEnum _measure = MeasureTypeEnum.unit;

  /// What a product is counted in; services stay in units.
  MeasureTypeEnum get measure => _measure;

  set measure(MeasureTypeEnum value) {
    _measure = value;
    notifyListeners();
  }

  CatalogItemKindEnum? _kind;

  /// From the route when registering, from the loaded item when editing.
  CatalogItemKindEnum? get kind => _kind;

  set kind(CatalogItemKindEnum? value) {
    _kind = value;
    notifyListeners();
  }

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
sealed class WorkspaceCatalogItemFormStoreState {
  const WorkspaceCatalogItemFormStoreState();

  factory WorkspaceCatalogItemFormStoreState.initial() =
      WorkspaceCatalogItemFormStoreInitialState;

  factory WorkspaceCatalogItemFormStoreState.loading() =
      WorkspaceCatalogItemFormStoreLoadingState;

  factory WorkspaceCatalogItemFormStoreState.success() =
      WorkspaceCatalogItemFormStoreSuccessState;

  factory WorkspaceCatalogItemFormStoreState.failure(Failure failure) =
      WorkspaceCatalogItemFormStoreFailureState;
}

class WorkspaceCatalogItemFormStoreInitialState
    extends WorkspaceCatalogItemFormStoreState {
  const WorkspaceCatalogItemFormStoreInitialState();
}

class WorkspaceCatalogItemFormStoreLoadingState
    extends WorkspaceCatalogItemFormStoreState {
  const WorkspaceCatalogItemFormStoreLoadingState();
}

/// The form is shown.
class WorkspaceCatalogItemFormStoreSuccessState
    extends WorkspaceCatalogItemFormStoreState {
  const WorkspaceCatalogItemFormStoreSuccessState();
}

class WorkspaceCatalogItemFormStoreFailureState
    extends WorkspaceCatalogItemFormStoreState {
  const WorkspaceCatalogItemFormStoreFailureState(this.failure);

  final Failure failure;
}
