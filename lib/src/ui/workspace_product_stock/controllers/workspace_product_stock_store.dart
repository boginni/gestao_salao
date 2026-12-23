import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/product_stock_entity.dart';
import '../../../domain/dto/entities/stock_movement_direction_enum.dart';

class WorkspaceProductStockStore extends ChangeNotifier
    implements ValueListenable<WorkspaceProductStockStoreState> {
  WorkspaceProductStockStoreState _state =
      WorkspaceProductStockStoreState.initial();

  WorkspaceProductStockStoreState get state => _state;

  set state(WorkspaceProductStockStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceProductStockStoreState get value => _state;

  final formKey = GlobalKey<FormState>();

  final quantityController = TextEditingController();

  final reasonController = TextEditingController();

  StockMovementDirectionEnum _direction = StockMovementDirectionEnum.incoming;

  StockMovementDirectionEnum get direction => _direction;

  set direction(StockMovementDirectionEnum value) {
    _direction = value;
    notifyListeners();
  }

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  @override
  void dispose() {
    quantityController.dispose();
    reasonController.dispose();
    super.dispose();
  }
}

sealed class WorkspaceProductStockStoreState {
  const WorkspaceProductStockStoreState();

  factory WorkspaceProductStockStoreState.initial() =
      WorkspaceProductStockStoreInitialState;

  factory WorkspaceProductStockStoreState.loading() =
      WorkspaceProductStockStoreLoadingState;

  factory WorkspaceProductStockStoreState.success(
    ProductStockEntity productStock,
  ) = WorkspaceProductStockStoreSuccessState;

  factory WorkspaceProductStockStoreState.failure(Failure failure) =
      WorkspaceProductStockStoreFailureState;
}

class WorkspaceProductStockStoreInitialState
    extends WorkspaceProductStockStoreState {
  const WorkspaceProductStockStoreInitialState();
}

class WorkspaceProductStockStoreLoadingState
    extends WorkspaceProductStockStoreState {
  const WorkspaceProductStockStoreLoadingState();
}

class WorkspaceProductStockStoreSuccessState
    extends WorkspaceProductStockStoreState {
  const WorkspaceProductStockStoreSuccessState(this.productStock);

  final ProductStockEntity productStock;
}

class WorkspaceProductStockStoreFailureState
    extends WorkspaceProductStockStoreState {
  const WorkspaceProductStockStoreFailureState(this.failure);

  final Failure failure;
}
