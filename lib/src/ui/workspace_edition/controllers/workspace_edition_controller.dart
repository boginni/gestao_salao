import 'package:flutter/foundation.dart';

import '../../../domain/dto/params/update_workspace_params.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/repositories/workspace_repository.dart';
import 'workspace_edition_store.dart';

class WorkspaceEditionController {
  const WorkspaceEditionController(
    this.repository, {
    required this.store,
    required this.workspaceId,
  });

  final WorkspaceRepository repository;

  final WorkspaceEditionStore store;

  final String? workspaceId;

  /// The store is kept between visits, so a form already filled keeps what
  /// the user typed.
  Future<void> init() async {
    final workspaceId = this.workspaceId ?? '';

    if (workspaceId.isEmpty) {
      store.state = WorkspaceEditionStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    final isFormShown = store.state is WorkspaceEditionStoreSuccessState;

    if (isFormShown) {
      return;
    }

    store.state = WorkspaceEditionStoreState.loading();

    final result = await repository.findMineById(workspaceId);

    if (result.isFailure) {
      store.state = WorkspaceEditionStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.nameController.text = result.success.name;
    store.addressController.text = result.success.address;
    store.state = WorkspaceEditionStoreState.success();
  }

  Future<void> save({required VoidCallback onSaved}) async {
    final isFormValid = store.formKey.currentState?.validate() ?? false;
    final isSaveBlocked = !isFormValid || store.isSaving;

    if (isSaveBlocked) {
      return;
    }

    store.hasSavingFailed = false;
    store.isSaving = true;

    final result = await repository.update(
      workspaceId ?? '',
      UpdateWorkspaceParams(
        name: store.nameController.text,
        address: store.addressController.text,
      ),
    );

    store.isSaving = false;

    if (result.isFailure) {
      store.hasSavingFailed = true;
      result.failure.throwError();
    }

    onSaved();
  }
}
