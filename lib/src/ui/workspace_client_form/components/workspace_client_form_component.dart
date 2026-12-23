import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/client_not_found_failure.dart';
import '../../../domain/logic/cpf_format.dart';
import '../controllers/workspace_client_form_store.dart';

class WorkspaceClientFormComponent extends StatelessWidget {
  const WorkspaceClientFormComponent({
    super.key,
    required this.store,
    required this.onSave,
    this.sections = const [],
    this.cpfFormat = const CpfFormat(),
    this.maxWidth = 720,
  });

  final WorkspaceClientFormStore store;

  final VoidCallback onSave;

  /// Below the form, such as its files; empty while creating.
  final List<Widget> sections;

  final CpfFormat cpfFormat;

  final double maxWidth;

  String? validateName(String? name, AppLocalizations l10n) {
    final isEmpty = (name ?? '').trim().isEmpty;

    return isEmpty ? l10n.this_field_is_required : null;
  }

  /// The CPF is optional, but an invoice for this client needs it.
  String? validateCpf(String? cpf, AppLocalizations l10n) {
    final normalizedCpf = cpfFormat.normalize(cpf ?? '');
    final isValidOrEmpty =
        normalizedCpf.isEmpty || cpfFormat.isValid(normalizedCpf);

    return isValidOrEmpty ? null : l10n.enter_a_valid_cpf;
  }

  String savingFailureText(Failure failure, AppLocalizations l10n) {
    return switch (failure) {
      ClientNotFoundFailure() => l10n.this_client_was_not_found,
      _ => l10n.could_not_save_the_client,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final savingFailure = store.savingFailure;
    final isEnabled = store.isSaving == false;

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
                    controller: store.cpfController,
                    enabled: isEnabled,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.cpf_optional,
                      helperText: l10n.needed_to_issue_invoices,
                    ),
                    validator: (cpf) => validateCpf(cpf, l10n),
                  ),
                  TextFormField(
                    controller: store.emailController,
                    enabled: isEnabled,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: l10n.email_optional),
                  ),
                  TextFormField(
                    controller: store.phoneController,
                    enabled: isEnabled,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(labelText: l10n.phone_optional),
                    onFieldSubmitted: (phone) => onSave(),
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
