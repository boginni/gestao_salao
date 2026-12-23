import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../entities/workspace_module_group_enum.dart';

class WorkspaceShellStore extends ChangeNotifier
    implements ValueListenable<WorkspaceShellStoreState> {
  WorkspaceShellStoreState _state = WorkspaceShellStoreState.initial();

  WorkspaceShellStoreState get state => _state;

  set state(WorkspaceShellStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceShellStoreState get value => _state;

  /// The Menu Drawer's groups the user left open.
  Set<WorkspaceModuleGroupEnum> _expandedModuleGroups = {};

  Set<WorkspaceModuleGroupEnum> get expandedModuleGroups =>
      _expandedModuleGroups;

  void setModuleGroupExpanded(
    WorkspaceModuleGroupEnum group, {
    required bool isExpanded,
  }) {
    _expandedModuleGroups = isExpanded
        ? {..._expandedModuleGroups, group}
        : {..._expandedModuleGroups}.difference({group});
    notifyListeners();
  }
}

sealed class WorkspaceShellStoreState {
  const WorkspaceShellStoreState();

  factory WorkspaceShellStoreState.initial() = WorkspaceShellStoreInitialState;

  factory WorkspaceShellStoreState.loading() = WorkspaceShellStoreLoadingState;

  factory WorkspaceShellStoreState.success(WorkspaceEntity workspace) =
      WorkspaceShellStoreSuccessState;

  factory WorkspaceShellStoreState.failure(Failure failure) =
      WorkspaceShellStoreFailureState;
}

class WorkspaceShellStoreInitialState extends WorkspaceShellStoreState {
  const WorkspaceShellStoreInitialState();
}

class WorkspaceShellStoreLoadingState extends WorkspaceShellStoreState {
  const WorkspaceShellStoreLoadingState();
}

class WorkspaceShellStoreSuccessState extends WorkspaceShellStoreState {
  const WorkspaceShellStoreSuccessState(this.workspace);

  final WorkspaceEntity workspace;
}

class WorkspaceShellStoreFailureState extends WorkspaceShellStoreState {
  const WorkspaceShellStoreFailureState(this.failure);

  final Failure failure;
}
