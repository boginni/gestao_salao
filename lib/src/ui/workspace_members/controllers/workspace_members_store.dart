import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/member_entity.dart';

class WorkspaceMembersStore extends ChangeNotifier
    implements ValueListenable<WorkspaceMembersStoreState> {
  WorkspaceMembersStoreState _state = WorkspaceMembersStoreState.initial();

  WorkspaceMembersStoreState get state => _state;

  set state(WorkspaceMembersStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceMembersStoreState get value => _state;

  String? _changingMemberUserId;

  /// The member whose role is being changed or who is being removed.
  String? get changingMemberUserId => _changingMemberUserId;

  set changingMemberUserId(String? value) {
    _changingMemberUserId = value;
    notifyListeners();
  }

  Failure? _memberChangeFailure;

  /// Why the last change to a member failed, shown above the list.
  Failure? get memberChangeFailure => _memberChangeFailure;

  set memberChangeFailure(Failure? value) {
    _memberChangeFailure = value;
    notifyListeners();
  }
}

sealed class WorkspaceMembersStoreState {
  const WorkspaceMembersStoreState();

  factory WorkspaceMembersStoreState.initial() =
      WorkspaceMembersStoreInitialState;

  factory WorkspaceMembersStoreState.loading() =
      WorkspaceMembersStoreLoadingState;

  factory WorkspaceMembersStoreState.success(List<MemberEntity> members) =
      WorkspaceMembersStoreSuccessState;

  factory WorkspaceMembersStoreState.failure(Failure failure) =
      WorkspaceMembersStoreFailureState;
}

class WorkspaceMembersStoreInitialState extends WorkspaceMembersStoreState {
  const WorkspaceMembersStoreInitialState();
}

class WorkspaceMembersStoreLoadingState extends WorkspaceMembersStoreState {
  const WorkspaceMembersStoreLoadingState();
}

class WorkspaceMembersStoreSuccessState extends WorkspaceMembersStoreState {
  const WorkspaceMembersStoreSuccessState(this.members);

  final List<MemberEntity> members;
}

class WorkspaceMembersStoreFailureState extends WorkspaceMembersStoreState {
  const WorkspaceMembersStoreFailureState(this.failure);

  final Failure failure;
}
