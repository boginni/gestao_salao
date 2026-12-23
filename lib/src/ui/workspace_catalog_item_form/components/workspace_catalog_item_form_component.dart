import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../../domain/failures/catalog_item_not_found_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/logic/money_format.dart';
import '../controllers/workspace_catalog_item_form_store.dart';
import 'catalog_item_measure_fields_component.dart';

class WorkspaceCatalogItemFormComponent extends StatelessWidget {
  const WorkspaceCatalogItemFormComponent({
    super.key,
    required this.store,
    required this.onSave,
    this.sections = const [],
    this.moneyFormat = const MoneyFormat(),
    this.maxWidth = 720,
  });

  final WorkspaceCatalogItemFormStore store;

  final VoidCallback onSave;

  /// Below the form, such as its files; empty while creating.
  final List<Widget> sections;

  final MoneyFormat moneyFormat;

  final double maxWidth;

  String? validateName(String? name, AppLocalizations l10n) {
    final isEmpty = (name ?? '').trim().isEmpty;

    return isEmpty ? l10n.this_field_is_required : null;
  }

  String? validatePrice(String? price, AppLocalizations l10n) {
    final isPrice = moneyFormat.parseCents(price ?? '') != null;

    return isPrice ? null : l10n.enter_a_price_such_as_x('80,00');
  }

  String savingFailureText(Failure failure, AppLocalizations l10n) {
    return switch (failure) {
      CatalogItemNotFoundFailure() => l10n.this_item_was_not_found,
      WorkspaceAccessDeniedFailure() =>
        l10n.only_owners_and_administrators_can_change_the_catalog,
      _ => l10n.could_not_save_the_item,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final savingFailure = store.savingFailure;
    final isEnabled = store.isSaving == false;
    final isProduct = store.kind == CatalogItemKindEnum.product;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Form(
          key: store.formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  TextFormField(
                    controller: store.nameController,
                    enabled: isEnabled,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: l10n.name),
                    validator: (name) => validateName(name, l10n),
                  ),
                  TextFormField(
                    controller: store.descriptionController,
                    enabled: isEnabled,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: l10n.description_optional,
                      helperText: l10n.shown_on_the_invoice,
                    ),
                  ),
                  TextFormField(
                    controller: store.priceController,
                    enabled: isEnabled,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: l10n.price,
                      prefixText: '${moneyFormat.currencySymbol} ',
                    ),
                    validator: (price) => validatePrice(price, l10n),
                    onFieldSubmitted: (price) => onSave(),
                  ),
                  if (isProduct)
                    CatalogItemMeasureFieldsComponent(
                      store: store,
                      isEnabled: isEnabled,
                    ),
                  if (savingFailure != null)
                    Text(
                      savingFailureText(savingFailure, l10n),
                      style: TextStyle(color: colorScheme.error),
                    ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton(
                      onPressed: isEnabled ? onSave : null,
                      child: Text(l10n.save),
                    ),
                  ),
                ],
              ),

              for (final section in sections)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: section,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
