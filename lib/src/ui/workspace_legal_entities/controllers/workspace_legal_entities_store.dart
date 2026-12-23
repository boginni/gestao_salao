import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/legal_entity_entity.dart';

class WorkspaceLegalEntitiesStore extends ChangeNotifier
    implements ValueListenable<WorkspaceLegalEntitiesStoreState> {
  WorkspaceLegalEntitiesStoreState _state =
      WorkspaceLegalEntitiesStoreState.initial();

  WorkspaceLegalEntitiesStoreState get state => _state;

  set state(WorkspaceLegalEntitiesStoreState value) {
    _state = value;
    notifyListeners();
  }

  final cardsScrollController = ScrollController();

  @override
  WorkspaceLegalEntitiesStoreState get value => _state;

  @override
  void dispose() {
    cardsScrollController.dispose();
    super.dispose();
  }
}

sealed class WorkspaceLegalEntitiesStoreState {
  const WorkspaceLegalEntitiesStoreState();

  factory WorkspaceLegalEntitiesStoreState.initial() =
      WorkspaceLegalEntitiesStoreInitialState;

  factory WorkspaceLegalEntitiesStoreState.loading() =
      WorkspaceLegalEntitiesStoreLoadingState;

  factory WorkspaceLegalEntitiesStoreState.empty() =
      WorkspaceLegalEntitiesStoreEmptyState;

  factory WorkspaceLegalEntitiesStoreState.success(
    List<LegalEntityEntity> legalEntities,
  ) = WorkspaceLegalEntitiesStoreSuccessState;

  factory WorkspaceLegalEntitiesStoreState.failure(Failure failure) =
      WorkspaceLegalEntitiesStoreFailureState;
}

class WorkspaceLegalEntitiesStoreInitialState
    extends WorkspaceLegalEntitiesStoreState {
  const WorkspaceLegalEntitiesStoreInitialState();
}

class WorkspaceLegalEntitiesStoreLoadingState
    extends WorkspaceLegalEntitiesStoreState {
  const WorkspaceLegalEntitiesStoreLoadingState();
}

class WorkspaceLegalEntitiesStoreEmptyState
    extends WorkspaceLegalEntitiesStoreState {
  const WorkspaceLegalEntitiesStoreEmptyState();
}

class WorkspaceLegalEntitiesStoreSuccessState
    extends WorkspaceLegalEntitiesStoreState {
  const WorkspaceLegalEntitiesStoreSuccessState(this.legalEntities);

  final List<LegalEntityEntity> legalEntities;
}

class WorkspaceLegalEntitiesStoreFailureState
    extends WorkspaceLegalEntitiesStoreState {
  const WorkspaceLegalEntitiesStoreFailureState(this.failure);

  final Failure failure;
}
