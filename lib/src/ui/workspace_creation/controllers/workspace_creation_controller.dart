import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../../../domain/dto/params/create_workspace_params.dart';
import '../../../domain/repositories/workspace_repository.dart';
import 'workspace_creation_store.dart';

class WorkspaceCreationController {
  const WorkspaceCreationController(
    this.repository, {
    required this.store,
  });

  final WorkspaceRepository repository;

  final WorkspaceCreationStore store;

  Future<void> create({
    required ValueChanged<WorkspaceEntity> onCreated,
  }) async {
    final isFormValid = store.formKey.currentState?.validate() ?? false;
    final isSaveBlocked = !isFormValid || store.isSaving;

    if (isSaveBlocked) {
      return;
    }

    store.hasCreationFailed = false;
    store.isSaving = true;

    final result = await repository.create(
      CreateWorkspaceParams(
        name: store.nameController.text,
        address: store.addressController.text,
      ),
    );

    store.isSaving = false;

    if (result.isFailure) {
      store.hasCreationFailed = true;
      result.failure.throwError();
    }

    store.nameController.clear();
    store.addressController.clear();
    onCreated(result.success);
  }
}
