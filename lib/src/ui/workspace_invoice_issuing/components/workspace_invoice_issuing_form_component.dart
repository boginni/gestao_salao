import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/logic/cpf_format.dart';
import '../../../domain/logic/money_format.dart';
import '../controllers/workspace_invoice_issuing_store.dart';
import '../entities/invoice_issuing_options_entity.dart';
import 'invoice_choice_field_widget.dart';

/// One service for one client, issued by one legal entity.
class WorkspaceInvoiceIssuingFormComponent extends StatelessWidget {
  const WorkspaceInvoiceIssuingFormComponent({
    super.key,
    required this.store,
    required this.options,
    required this.onIssue,
    this.moneyFormat = const MoneyFormat(),
    this.cpfFormat = const CpfFormat(),
    this.maxWidth = 720,
  });

  final WorkspaceInvoiceIssuingStore store;

  final InvoiceIssuingOptionsEntity options;

  final VoidCallback onIssue;

  final MoneyFormat moneyFormat;

  final CpfFormat cpfFormat;

  final double maxWidth;

  /// The trade name, or the legal name when there is none.
  Map<String, String> legalEntityChoices() {
    return {
      for (final legalEntity in options.legalEntities)
        legalEntity.id: legalEntity.tradeName.isEmpty
            ? legalEntity.legalName
            : legalEntity.tradeName,
    };
  }

  Map<String, String> clientChoices() {
    return {
      for (final client in options.clients)
        client.id: client.cpf.isEmpty
            ? client.name
            : '${client.name} · ${cpfFormat.toDisplay(client.cpf)}',
    };
  }

  Map<String, String> serviceChoices() {
    return {
      for (final service in options.services)
        service.id:
            '${service.name} · ${moneyFormat.toDisplay(service.priceCents)}',
    };
  }

  String issuingFailureText(Failure failure, AppLocalizations l10n) {
    return switch (failure) {
      WorkspaceAccessDeniedFailure() =>
        l10n.only_owners_and_administrators_can_see_invoices,
      _ => l10n.could_not_issue_the_invoice,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final issuingFailure = store.issuingFailure;
    final isEnabled = store.isIssuing == false;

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
                  InvoiceChoiceFieldWidget(
                    label: l10n.issued_by,
                    helperText: options.legalEntities.isEmpty
                        ? l10n.register_a_legal_entity_in_admin_first
                        : null,
                    chosenId: store.legalEntityId,
                    choices: legalEntityChoices(),
                    isEnabled: isEnabled,
                    onChanged: (legalEntityId) =>
                        store.legalEntityId = legalEntityId,
                  ),
                  InvoiceChoiceFieldWidget(
                    label: l10n.client,
                    helperText: options.clients.isEmpty
                        ? l10n.register_a_client_first
                        : l10n.without_a_cpf_the_invoice_has_no_taker,
                    chosenId: store.clientId,
                    choices: clientChoices(),
                    isEnabled: isEnabled,
                    onChanged: (clientId) => store.clientId = clientId,
                  ),
                  InvoiceChoiceFieldWidget(
                    label: l10n.service,
                    helperText: options.services.isEmpty
                        ? l10n.register_a_service_first
                        : null,
                    chosenId: store.serviceId,
                    choices: serviceChoices(),
                    isEnabled: isEnabled,
                    onChanged: (serviceId) => store.serviceId = serviceId,
                  ),
                  if (issuingFailure != null)
                    Text(
                      issuingFailureText(issuingFailure, l10n),
                      style: TextStyle(color: colorScheme.error),
                    ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton(
                      onPressed: isEnabled ? onIssue : null,
                      child: Text(l10n.issue_invoice),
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
