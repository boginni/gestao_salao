import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/stock_movement_entity.dart';

class WorkspaceStockMovementsStore extends ChangeNotifier
    implements ValueListenable<WorkspaceStockMovementsStoreState> {
  WorkspaceStockMovementsStoreState _state =
      WorkspaceStockMovementsStoreState.initial();

  WorkspaceStockMovementsStoreState get state => _state;

  set state(WorkspaceStockMovementsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceStockMovementsStoreState get value => _state;
}

sealed class WorkspaceStockMovementsStoreState {
  const WorkspaceStockMovementsStoreState();

  factory WorkspaceStockMovementsStoreState.initial() =
      WorkspaceStockMovementsStoreInitialState;

  factory WorkspaceStockMovementsStoreState.loading() =
      WorkspaceStockMovementsStoreLoadingState;

  factory WorkspaceStockMovementsStoreState.success(
    List<StockMovementEntity> movements,
  ) = WorkspaceStockMovementsStoreSuccessState;

  factory WorkspaceStockMovementsStoreState.failure(Failure failure) =
      WorkspaceStockMovementsStoreFailureState;
}

class WorkspaceStockMovementsStoreInitialState
    extends WorkspaceStockMovementsStoreState {
  const WorkspaceStockMovementsStoreInitialState();
}

class WorkspaceStockMovementsStoreLoadingState
    extends WorkspaceStockMovementsStoreState {
  const WorkspaceStockMovementsStoreLoadingState();
}

class WorkspaceStockMovementsStoreSuccessState
    extends WorkspaceStockMovementsStoreState {
  const WorkspaceStockMovementsStoreSuccessState(this.movements);

  final List<StockMovementEntity> movements;
}

class WorkspaceStockMovementsStoreFailureState
    extends WorkspaceStockMovementsStoreState {
  const WorkspaceStockMovementsStoreFailureState(this.failure);

  final Failure failure;
}
