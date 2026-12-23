import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/catalog_item_entity.dart';
import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/dto/entities/measure_type_enum.dart';
import '../../../domain/dto/params/catalog_item_params.dart';
import '../../../domain/failures/catalog_item_not_found_failure.dart';
import '../../../domain/failures/invalid_catalog_item_params_failure.dart';
import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/logic/money_format.dart';
import '../../../domain/repositories/catalog_item_repository.dart';
import '../entities/catalog_item_form_mode_enum.dart';
import 'workspace_catalog_item_form_store.dart';

class WorkspaceCatalogItemFormController {
  const WorkspaceCatalogItemFormController(
    this.repository, {
    required this.store,
    required this.mode,
    required this.workspaceId,
    required this.catalogItemId,
    required this.kind,
    this.moneyFormat = const MoneyFormat(),
  });

  final CatalogItemRepository repository;

  final WorkspaceCatalogItemFormStore store;

  final CatalogItemFormModeEnum mode;

  final String? workspaceId;

  /// Only used when editing.
  final String? catalogItemId;

  /// Only used when registering; editing takes the loaded item's.
  final CatalogItemKindEnum? kind;

  final MoneyFormat moneyFormat;

  bool get isEditing => mode == CatalogItemFormModeEnum.edition;

  /// The store is kept between visits, so a form already shown keeps what
  /// the user typed. Saving or deleting sets it back to initial.
  Future<void> init() async {
    final hasWorkspaceId = workspaceId?.isNotEmpty ?? false;
    final hasCatalogItemId = catalogItemId?.isNotEmpty ?? false;
    final hasKind = kind != null;
    final isMissingCatalogItemId = isEditing && hasCatalogItemId == false;
    final isMissingKind = isEditing == false && hasKind == false;
    final isMissingParams =
        hasWorkspaceId == false || isMissingCatalogItemId || isMissingKind;

    if (isMissingParams) {
      store.state = WorkspaceCatalogItemFormStoreState.failure(
        InvalidRouteParamsFailure(StackTrace.current),
      );
      return;
    }

    final isFormShown =
        store.state is WorkspaceCatalogItemFormStoreSuccessState;

    if (isFormShown) {
      return;
    }

    if (isEditing == false) {
      store.kind = kind;
      store.state = WorkspaceCatalogItemFormStoreState.success();
      return;
    }

    store.state = WorkspaceCatalogItemFormStoreState.loading();

    final result = await repository.findById(
      workspaceId ?? '',
      catalogItemId ?? '',
    );

    if (result.isFailure) {
      store.state = WorkspaceCatalogItemFormStoreState.failure(result.failure);

      final isExpected = result.failure is CatalogItemNotFoundFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    fillForm(result.success);
    store.state = WorkspaceCatalogItemFormStoreState.success();
  }

  void fillForm(CatalogItemEntity catalogItem) {
    store.kind = catalogItem.kind;
    store.nameController.text = catalogItem.name;
    store.descriptionController.text = catalogItem.description;
    store.priceController.text = moneyFormat.toEditable(
      catalogItem.priceCents,
    );
    store.measure = catalogItem.measure;
    store.contentAmountController.text = '${catalogItem.contentAmount}';
  }

  CatalogItemParams paramsFromForm() {
    return CatalogItemParams(
      kind: store.kind,
      name: store.nameController.text,
      description: store.descriptionController.text,
      priceCents: moneyFormat.parseCents(store.priceController.text),
      measure: store.measure,
      contentAmount: int.tryParse(store.contentAmountController.text.trim()),
    );
  }

  /// Invalid data, a missing item or being denied (workers can't change the
  /// catalog) are answers the form shows, so only other failures are
  /// reported.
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
            catalogItemId ?? '',
            paramsFromForm(),
          )
        : await repository.create(workspaceId ?? '', paramsFromForm());

    store.isSaving = false;

    if (result.isFailure) {
      store.savingFailure = result.failure;

      final isExpected =
          result.failure is InvalidCatalogItemParamsFailure ||
          result.failure is CatalogItemNotFoundFailure ||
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

    final result = await repository.delete(
      workspaceId ?? '',
      catalogItemId ?? '',
    );

    store.isSaving = false;

    if (result.isFailure) {
      store.savingFailure = result.failure;

      final isExpected =
          result.failure is CatalogItemNotFoundFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    clearForm();
    onDeleted();
  }

  /// The kind stays, so going back still leads to its module.
  void clearForm() {
    for (final textController in store.textControllers) {
      textController.clear();
    }

    store.contentAmountController.text = '1';
    store.measure = MeasureTypeEnum.unit;
    store.state = WorkspaceCatalogItemFormStoreState.initial();
  }
}
