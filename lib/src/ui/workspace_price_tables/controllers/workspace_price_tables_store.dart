import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/price_sheet_entity.dart';

class WorkspacePriceTablesStore extends ChangeNotifier
    implements ValueListenable<WorkspacePriceTablesStoreState> {
  WorkspacePriceTablesStoreState _state =
      WorkspacePriceTablesStoreState.initial();

  WorkspacePriceTablesStoreState get state => _state;

  set state(WorkspacePriceTablesStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspacePriceTablesStoreState get value => _state;

  /// Empty for the default table, the first one.
  String _selectedPriceTableId = '';

  String get selectedPriceTableId => _selectedPriceTableId;

  set selectedPriceTableId(String value) {
    _selectedPriceTableId = value;
    notifyListeners();
  }

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  /// What the new table or rename dialog shows.
  final priceTableNameController = TextEditingController();

  /// What the price dialog shows.
  final priceController = TextEditingController();

  @override
  void dispose() {
    priceTableNameController.dispose();
    priceController.dispose();
    super.dispose();
  }
}

sealed class WorkspacePriceTablesStoreState {
  const WorkspacePriceTablesStoreState();

  factory WorkspacePriceTablesStoreState.initial() =
      WorkspacePriceTablesStoreInitialState;

  factory WorkspacePriceTablesStoreState.loading() =
      WorkspacePriceTablesStoreLoadingState;

  factory WorkspacePriceTablesStoreState.success(PriceSheetEntity priceSheet) =
      WorkspacePriceTablesStoreSuccessState;

  factory WorkspacePriceTablesStoreState.failure(Failure failure) =
      WorkspacePriceTablesStoreFailureState;
}

class WorkspacePriceTablesStoreInitialState
    extends WorkspacePriceTablesStoreState {
  const WorkspacePriceTablesStoreInitialState();
}

class WorkspacePriceTablesStoreLoadingState
    extends WorkspacePriceTablesStoreState {
  const WorkspacePriceTablesStoreLoadingState();
}

class WorkspacePriceTablesStoreSuccessState
    extends WorkspacePriceTablesStoreState {
  const WorkspacePriceTablesStoreSuccessState(this.priceSheet);

  final PriceSheetEntity priceSheet;
}

class WorkspacePriceTablesStoreFailureState
    extends WorkspacePriceTablesStoreState {
  const WorkspacePriceTablesStoreFailureState(this.failure);

  final Failure failure;
}
