import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/address_entity.dart';
import '../../../domain/dto/entities/legal_entity_entity.dart';
import '../../../domain/dto/params/legal_entity_params.dart';
import '../../../domain/failures/invalid_legal_entity_params_failure.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/legal_entity_already_exists_failure.dart';
import '../../../domain/failures/legal_entity_not_found_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/legal_entity_repository.dart';
import '../entities/legal_entity_form_mode_enum.dart';
import 'workspace_legal_entity_form_store.dart';

class WorkspaceLegalEntityFormController {
  const WorkspaceLegalEntityFormController(
    this.repository, {
    required this.store,
    required this.mode,
    required this.workspaceId,
    required this.legalEntityId,
  });

  final LegalEntityRepository repository;

  final WorkspaceLegalEntityFormStore store;

  final LegalEntityFormModeEnum mode;

  final String? workspaceId;

  /// Only used when editing.
  final String? legalEntityId;

  /// The store is kept between visits, so a form already shown keeps what
  /// the user typed. A registration starts empty again once saved, as saving
  /// sets the store back to initial.
  Future<void> init() async {
    final hasWorkspaceId = workspaceId?.isNotEmpty ?? false;
    final hasLegalEntityId = legalEntityId?.isNotEmpty ?? false;
    final isEditing = mode == LegalEntityFormModeEnum.edition;
    final isCreating = mode == LegalEntityFormModeEnum.creation;
    final isMissingLegalEntityId = isEditing && !hasLegalEntityId;
    final isMissingParams = !hasWorkspaceId || isMissingLegalEntityId;

    if (isMissingParams) {
      store.state = WorkspaceLegalEntityFormStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    final isFormShown =
        store.state is WorkspaceLegalEntityFormStoreSuccessState;

    if (isFormShown) {
      return;
    }

    if (isCreating) {
      store.state = WorkspaceLegalEntityFormStoreState.success();
      return;
    }

    store.state = WorkspaceLegalEntityFormStoreState.loading();

    final result = await repository.findById(
      workspaceId ?? '',
      legalEntityId ?? '',
    );

    if (result.isFailure) {
      store.state = WorkspaceLegalEntityFormStoreState.failure(result.failure);

      final isExpected =
          result.failure is LegalEntityNotFoundFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    fillForm(result.success);
    store.state = WorkspaceLegalEntityFormStoreState.success();
  }

  void fillForm(LegalEntityEntity legalEntity) {
    final address = legalEntity.address;

    store.cnpjController.text = legalEntity.cnpj;
    store.legalNameController.text = legalEntity.legalName;
    store.tradeNameController.text = legalEntity.tradeName;
    store.municipalRegistrationController.text =
        legalEntity.municipalRegistration;
    store.municipalityCodeController.text = legalEntity.municipalityCode;
    store.taxRegime = legalEntity.taxRegime;
    store.postalCodeController.text = address.postalCode;
    store.streetController.text = address.street;
    store.numberController.text = address.number;
    store.complementController.text = address.complement;
    store.districtController.text = address.district;
    store.cityController.text = address.city;
    store.stateController.text = address.state;
  }

  LegalEntityParams paramsFromForm() {
    return LegalEntityParams(
      cnpj: store.cnpjController.text,
      legalName: store.legalNameController.text,
      tradeName: store.tradeNameController.text,
      municipalRegistration: store.municipalRegistrationController.text,
      municipalityCode: store.municipalityCodeController.text,
      taxRegime: store.taxRegime,
      address: AddressEntity(
        postalCode: store.postalCodeController.text,
        street: store.streetController.text,
        number: store.numberController.text,
        complement: store.complementController.text,
        district: store.districtController.text,
        city: store.cityController.text,
        state: store.stateController.text,
      ),
    );
  }

  /// A taken CNPJ, invalid data, a missing legal entity or being denied are
  /// answers the form shows, so only other failures are reported.
  Future<void> save({required VoidCallback onSaved}) async {
    final isFormValid = store.formKey.currentState?.validate() ?? false;
    final isSaveBlocked = !isFormValid || store.isSaving;

    if (isSaveBlocked) {
      return;
    }

    store.savingFailure = null;
    store.isSaving = true;

    final isEditing = mode == LegalEntityFormModeEnum.edition;
    final isCreating = mode == LegalEntityFormModeEnum.creation;
    final result = isEditing
        ? await repository.update(
            workspaceId ?? '',
            legalEntityId ?? '',
            paramsFromForm(),
          )
        : await repository.create(workspaceId ?? '', paramsFromForm());

    store.isSaving = false;

    if (result.isFailure) {
      store.savingFailure = result.failure;

      final isExpected =
          result.failure is LegalEntityAlreadyExistsFailure ||
          result.failure is InvalidLegalEntityParamsFailure ||
          result.failure is LegalEntityNotFoundFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    if (isCreating) {
      clearForm();
    }

    onSaved();
  }

  void clearForm() {
    for (final textController in store.textControllers) {
      textController.clear();
    }

    store.taxRegime = null;
    store.state = WorkspaceLegalEntityFormStoreState.initial();
  }
}
