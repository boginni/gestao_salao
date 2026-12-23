import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/member_addition_entity.dart';
import '../../../domain/dto/entities/member_role_enum.dart';

class WorkspaceMemberAdditionStore extends ChangeNotifier
    implements ValueListenable<WorkspaceMemberAdditionStoreState> {
  WorkspaceMemberAdditionStoreState _state =
      WorkspaceMemberAdditionStoreState.initial();

  WorkspaceMemberAdditionStoreState get state => _state;

  set state(WorkspaceMemberAdditionStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  WorkspaceMemberAdditionStoreState get value => _state;

  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();

  final nameController = TextEditingController();

  MemberRoleEnum _role = MemberRoleEnum.worker;

  MemberRoleEnum get role => _role;

  set role(MemberRoleEnum value) {
    _role = value;
    notifyListeners();
  }

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  Failure? _additionFailure;

  /// Why the last try to add failed, shown under the form.
  Failure? get additionFailure => _additionFailure;

  set additionFailure(Failure? value) {
    _additionFailure = value;
    notifyListeners();
  }

  @override
  void dispose() {
    emailController.dispose();
    nameController.dispose();
    super.dispose();
  }
}

sealed class WorkspaceMemberAdditionStoreState {
  const WorkspaceMemberAdditionStoreState();

  /// The form.
  factory WorkspaceMemberAdditionStoreState.initial() =
      WorkspaceMemberAdditionStoreInitialState;

  factory WorkspaceMemberAdditionStoreState.success(
    MemberAdditionEntity addition,
  ) = WorkspaceMemberAdditionStoreSuccessState;

  factory WorkspaceMemberAdditionStoreState.failure(Failure failure) =
      WorkspaceMemberAdditionStoreFailureState;
}

class WorkspaceMemberAdditionStoreInitialState
    extends WorkspaceMemberAdditionStoreState {
  const WorkspaceMemberAdditionStoreInitialState();
}

class WorkspaceMemberAdditionStoreSuccessState
    extends WorkspaceMemberAdditionStoreState {
  const WorkspaceMemberAdditionStoreSuccessState(this.addition);

  final MemberAdditionEntity addition;
}

class WorkspaceMemberAdditionStoreFailureState
    extends WorkspaceMemberAdditionStoreState {
  const WorkspaceMemberAdditionStoreFailureState(this.failure);

  final Failure failure;
}
