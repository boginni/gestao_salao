import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/tax_regime_enum.dart';
import '../../../domain/logic/cnpj_format.dart';
import '../controllers/workspace_legal_entity_form_store.dart';
import '../extensions/tax_regime_enum_extensions.dart';
import 'form_field_pair_widget.dart';

/// CNPJ, tax regime and names.
class LegalEntityIdentificationFieldsComponent extends StatelessWidget {
  const LegalEntityIdentificationFieldsComponent({
    super.key,
    required this.store,
    this.cnpjFormat = const CnpjFormat(),
  });

  final WorkspaceLegalEntityFormStore store;

  final CnpjFormat cnpjFormat;

  String? validateCnpj(String? cnpj, AppLocalizations l10n) {
    final normalizedCnpj = cnpjFormat.normalize(cnpj ?? '');

    return cnpjFormat.isValid(normalizedCnpj) ? null : l10n.enter_a_valid_cnpj;
  }

  String? validateTaxRegime(TaxRegimeEnum? taxRegime, AppLocalizations l10n) {
    return taxRegime == null ? l10n.choose_a_tax_regime : null;
  }

  String? validateLegalName(String? legalName, AppLocalizations l10n) {
    final isEmpty = (legalName ?? '').trim().isEmpty;

    return isEmpty ? l10n.this_field_is_required : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isEnabled = !store.isSaving;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(l10n.fiscal_data, style: theme.textTheme.titleMedium),
        FormFieldPairWidget(
          first: TextFormField(
            controller: store.cnpjController,
            enabled: isEnabled,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.cnpj),
            validator: (cnpj) => validateCnpj(cnpj, l10n),
          ),
          second: DropdownButtonFormField<TaxRegimeEnum>(
            key: ValueKey(store.taxRegime),
            initialValue: store.taxRegime,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.tax_regime),
            items: [
              for (final taxRegime in TaxRegimeEnum.values)
                DropdownMenuItem(
                  value: taxRegime,
                  child: Text(taxRegime.labelIn(l10n)),
                ),
            ],
            onChanged: isEnabled
                ? (taxRegime) => store.taxRegime = taxRegime
                : null,
            validator: (taxRegime) => validateTaxRegime(taxRegime, l10n),
          ),
        ),
        TextFormField(
          controller: store.legalNameController,
          enabled: isEnabled,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.legal_name),
          validator: (legalName) => validateLegalName(legalName, l10n),
        ),
        FormFieldPairWidget(
          first: TextFormField(
            controller: store.tradeNameController,
            enabled: isEnabled,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.trade_name_optional),
          ),
          second: TextFormField(
            controller: store.municipalRegistrationController,
            enabled: isEnabled,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.municipal_registration_optional,
            ),
          ),
        ),
      ],
    );
  }
}
