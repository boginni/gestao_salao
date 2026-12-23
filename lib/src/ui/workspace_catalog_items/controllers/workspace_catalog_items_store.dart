import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/catalog_item_entity.dart';

class WorkspaceCatalogItemsStore extends ChangeNotifier
    implements ValueListenable<WorkspaceCatalogItemsStoreState> {
  WorkspaceCatalogItemsStoreState _state =
      WorkspaceCatalogItemsStoreState.initial();

  WorkspaceCatalogItemsStoreState get state => _state;

  set state(WorkspaceCatalogItemsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceCatalogItemsStoreState get value => _state;
}

sealed class WorkspaceCatalogItemsStoreState {
  const WorkspaceCatalogItemsStoreState();

  factory WorkspaceCatalogItemsStoreState.initial() =
      WorkspaceCatalogItemsStoreInitialState;

  factory WorkspaceCatalogItemsStoreState.loading() =
      WorkspaceCatalogItemsStoreLoadingState;

  factory WorkspaceCatalogItemsStoreState.empty() =
      WorkspaceCatalogItemsStoreEmptyState;

  factory WorkspaceCatalogItemsStoreState.success(
    List<CatalogItemEntity> catalogItems,
  ) = WorkspaceCatalogItemsStoreSuccessState;

  factory WorkspaceCatalogItemsStoreState.failure(Failure failure) =
      WorkspaceCatalogItemsStoreFailureState;
}

class WorkspaceCatalogItemsStoreInitialState
    extends WorkspaceCatalogItemsStoreState {
  const WorkspaceCatalogItemsStoreInitialState();
}

class WorkspaceCatalogItemsStoreLoadingState
    extends WorkspaceCatalogItemsStoreState {
  const WorkspaceCatalogItemsStoreLoadingState();
}

class WorkspaceCatalogItemsStoreEmptyState
    extends WorkspaceCatalogItemsStoreState {
  const WorkspaceCatalogItemsStoreEmptyState();
}

class WorkspaceCatalogItemsStoreSuccessState
    extends WorkspaceCatalogItemsStoreState {
  const WorkspaceCatalogItemsStoreSuccessState(this.catalogItems);

  final List<CatalogItemEntity> catalogItems;
}

class WorkspaceCatalogItemsStoreFailureState
    extends WorkspaceCatalogItemsStoreState {
  const WorkspaceCatalogItemsStoreFailureState(this.failure);

  final Failure failure;
}
