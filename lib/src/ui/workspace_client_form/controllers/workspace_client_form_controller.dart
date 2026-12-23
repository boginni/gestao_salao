import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/client_entity.dart';
import '../../../domain/dto/params/client_params.dart';
import '../../../domain/failures/client_not_found_failure.dart';
import '../../../domain/failures/invalid_client_params_failure.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/client_repository.dart';
import '../entities/client_form_mode_enum.dart';
import 'workspace_client_form_store.dart';

class WorkspaceClientFormController {
  const WorkspaceClientFormController(
    this.repository, {
    required this.store,
    required this.mode,
    required this.workspaceId,
    required this.clientId,
  });

  final ClientRepository repository;

  final WorkspaceClientFormStore store;

  final ClientFormModeEnum mode;

  final String? workspaceId;

  /// Only used when editing.
  final String? clientId;

  bool get isEditing => mode == ClientFormModeEnum.edition;

  /// The store is kept between visits, so a form already shown keeps what
  /// the user typed. A registration starts empty again once saved, as saving
  /// sets the store back to initial.
  Future<void> init() async {
    final hasWorkspaceId = workspaceId?.isNotEmpty ?? false;
    final hasClientId = clientId?.isNotEmpty ?? false;
    final isMissingClientId = isEditing && hasClientId == false;
    final isMissingParams = hasWorkspaceId == false || isMissingClientId;

    if (isMissingParams) {
      store.state = WorkspaceClientFormStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    final isFormShown = store.state is WorkspaceClientFormStoreSuccessState;

    if (isFormShown) {
      return;
    }

    if (isEditing == false) {
      store.state = WorkspaceClientFormStoreState.success();
      return;
    }

    store.state = WorkspaceClientFormStoreState.loading();

    final result = await repository.findById(workspaceId ?? '', clientId ?? '');

    if (result.isFailure) {
      store.state = WorkspaceClientFormStoreState.failure(result.failure);

      final isExpected =
          result.failure is ClientNotFoundFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    fillForm(result.success);
    store.state = WorkspaceClientFormStoreState.success();
  }

  void fillForm(ClientEntity client) {
    store.nameController.text = client.name;
    store.cpfController.text = client.cpf;
    store.emailController.text = client.email;
    store.phoneController.text = client.phone;
  }

  ClientParams paramsFromForm() {
    return ClientParams(
      name: store.nameController.text,
      cpf: store.cpfController.text,
      email: store.emailController.text,
      phone: store.phoneController.text,
    );
  }

  /// Invalid data, a missing client or being denied are answers the form
  /// shows, so only other failures are reported.
  Future<void> save({required VoidCallback onSaved}) async {
    final isFormValid = store.formKey.currentState?.validate() ?? false;
    final isSaveBlocked = isFormValid == false || store.isSaving;

    if (isSaveBlocked) {
      return;
    }

    store.savingFailure = null;
    store.isSaving = true;

    final result = isEditing
        ? await repository.update(
            workspaceId ?? '',
            clientId ?? '',
            paramsFromForm(),
          )
        : await repository.create(workspaceId ?? '', paramsFromForm());

    store.isSaving = false;

    if (result.isFailure) {
      store.savingFailure = result.failure;

      final isExpected =
          result.failure is InvalidClientParamsFailure ||
          result.failure is ClientNotFoundFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    clearForm();
    onSaved();
  }

  Future<void> delete({required VoidCallback onDeleted}) async {
    if (store.isSaving) {
      return;
    }

    store.savingFailure = null;
    store.isSaving = true;

    final result = await repository.delete(workspaceId ?? '', clientId ?? '');

    store.isSaving = false;

    if (result.isFailure) {
      store.savingFailure = result.failure;

      final isExpected =
          result.failure is ClientNotFoundFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    clearForm();
    onDeleted();
  }

  /// An edition loads again on the next visit, so a later change made
  /// elsewhere is shown instead of what was typed here.
  void clearForm() {
    for (final textController in store.textControllers) {
      textController.clear();
    }

    store.state = WorkspaceClientFormStoreState.initial();
  }
}
