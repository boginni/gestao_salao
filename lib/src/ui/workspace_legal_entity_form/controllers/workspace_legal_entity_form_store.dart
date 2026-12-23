import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/tax_regime_enum.dart';

class WorkspaceLegalEntityFormStore extends ChangeNotifier
    implements ValueListenable<WorkspaceLegalEntityFormStoreState> {
  WorkspaceLegalEntityFormStoreState _state =
      WorkspaceLegalEntityFormStoreState.initial();

  WorkspaceLegalEntityFormStoreState get state => _state;

  set state(WorkspaceLegalEntityFormStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceLegalEntityFormStoreState get value => _state;

  final formKey = GlobalKey<FormState>();

  final cnpjController = TextEditingController();

  final legalNameController = TextEditingController();

  final tradeNameController = TextEditingController();

  final municipalRegistrationController = TextEditingController();

  final municipalityCodeController = TextEditingController();

  final postalCodeController = TextEditingController();

  final streetController = TextEditingController();

  final numberController = TextEditingController();

  final complementController = TextEditingController();

  final districtController = TextEditingController();

  final cityController = TextEditingController();

  final stateController = TextEditingController();

  List<TextEditingController> get textControllers => [
    cnpjController,
    legalNameController,
    tradeNameController,
    municipalRegistrationController,
    municipalityCodeController,
    postalCodeController,
    streetController,
    numberController,
    complementController,
    districtController,
    cityController,
    stateController,
  ];

  TaxRegimeEnum? _taxRegime;

  TaxRegimeEnum? get taxRegime => _taxRegime;

  set taxRegime(TaxRegimeEnum? value) {
    _taxRegime = value;
    notifyListeners();
  }

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  Failure? _savingFailure;

  /// Why the last save failed, shown above the save button.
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
sealed class WorkspaceLegalEntityFormStoreState {
  const WorkspaceLegalEntityFormStoreState();

  factory WorkspaceLegalEntityFormStoreState.initial() =
      WorkspaceLegalEntityFormStoreInitialState;

  factory WorkspaceLegalEntityFormStoreState.loading() =
      WorkspaceLegalEntityFormStoreLoadingState;

  factory WorkspaceLegalEntityFormStoreState.success() =
      WorkspaceLegalEntityFormStoreSuccessState;

  factory WorkspaceLegalEntityFormStoreState.failure(Failure failure) =
      WorkspaceLegalEntityFormStoreFailureState;
}

class WorkspaceLegalEntityFormStoreInitialState
    extends WorkspaceLegalEntityFormStoreState {
  const WorkspaceLegalEntityFormStoreInitialState();
}

class WorkspaceLegalEntityFormStoreLoadingState
    extends WorkspaceLegalEntityFormStoreState {
  const WorkspaceLegalEntityFormStoreLoadingState();
}

/// The form is shown.
class WorkspaceLegalEntityFormStoreSuccessState
    extends WorkspaceLegalEntityFormStoreState {
  const WorkspaceLegalEntityFormStoreSuccessState();
}

class WorkspaceLegalEntityFormStoreFailureState
    extends WorkspaceLegalEntityFormStoreState {
  const WorkspaceLegalEntityFormStoreFailureState(this.failure);

  final Failure failure;
}
