import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/legal_entity_already_exists_failure.dart';
import '../../../domain/failures/legal_entity_not_found_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../controllers/workspace_legal_entity_form_store.dart';
import 'legal_entity_address_fields_component.dart';
import 'legal_entity_identification_fields_component.dart';

class WorkspaceLegalEntityFormComponent extends StatelessWidget {
  const WorkspaceLegalEntityFormComponent({
    super.key,
    required this.store,
    required this.onSave,
    this.maxWidth = 720,
  });

  final WorkspaceLegalEntityFormStore store;

  final VoidCallback onSave;

  final double maxWidth;

  String savingFailureText(Failure failure, AppLocalizations l10n) {
    return switch (failure) {
      LegalEntityAlreadyExistsFailure() =>
        l10n.this_cnpj_is_already_registered_in_this_workspace,
      LegalEntityNotFoundFailure() => l10n.this_legal_entity_was_not_found,
      WorkspaceAccessDeniedFailure() =>
        l10n.only_owners_and_administrators_can_see_the_fiscal_data,
      _ => l10n.could_not_save_the_legal_entity,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final savingFailure = store.savingFailure;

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
                spacing: 24,
                children: [
                  LegalEntityIdentificationFieldsComponent(store: store),
                  LegalEntityAddressFieldsComponent(
                    store: store,
                    onSubmitted: onSave,
                  ),
                  if (savingFailure != null)
                    Text(
                      savingFailureText(savingFailure, l10n),
                      style: TextStyle(color: colorScheme.error),
                    ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton(
                      onPressed: store.isSaving ? null : onSave,
                      child: Text(l10n.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
