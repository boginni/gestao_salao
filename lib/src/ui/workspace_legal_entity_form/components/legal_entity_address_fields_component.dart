import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../controllers/workspace_legal_entity_form_store.dart';
import 'form_field_pair_widget.dart';

class LegalEntityAddressFieldsComponent extends StatelessWidget {
  const LegalEntityAddressFieldsComponent({
    super.key,
    required this.store,
    required this.onSubmitted,
  });

  final WorkspaceLegalEntityFormStore store;

  /// Called from the last field's keyboard action.
  final VoidCallback onSubmitted;

  static final _nonDigits = RegExp(r'\D');
  static final _stateShape = RegExp(r'^[A-Za-z]{2}$');
  static final _municipalityCodeShape = RegExp(r'^[0-9]{7}$');

  String? validateRequired(String? text, AppLocalizations l10n) {
    final isEmpty = (text ?? '').trim().isEmpty;

    return isEmpty ? l10n.this_field_is_required : null;
  }

  String? validatePostalCode(String? postalCode, AppLocalizations l10n) {
    final digits = (postalCode ?? '').replaceAll(_nonDigits, '');

    return digits.length == 8 ? null : l10n.enter_the_8_digits_of_the_cep;
  }

  String? validateMunicipalityCode(
    String? municipalityCode,
    AppLocalizations l10n,
  ) {
    final digits = (municipalityCode ?? '').replaceAll(_nonDigits, '');
    final isValidOrEmpty =
        digits.isEmpty || _municipalityCodeShape.hasMatch(digits);

    return isValidOrEmpty ? null : l10n.enter_the_7_digits_of_the_ibge_code;
  }

  String? validateState(String? state, AppLocalizations l10n) {
    final isTwoLetters = _stateShape.hasMatch((state ?? '').trim());

    return isTwoLetters ? null : l10n.enter_the_2_letters_of_the_state;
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
        Text(l10n.address, style: theme.textTheme.titleMedium),
        FormFieldPairWidget(
          first: TextFormField(
            controller: store.postalCodeController,
            enabled: isEnabled,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.cep),
            validator: (postalCode) => validatePostalCode(postalCode, l10n),
          ),
          second: TextFormField(
            controller: store.stateController,
            enabled: isEnabled,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.state_uf),
            validator: (state) => validateState(state, l10n),
          ),
        ),
        FormFieldPairWidget(
          firstFlex: 2,
          first: TextFormField(
            controller: store.cityController,
            enabled: isEnabled,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.city),
            validator: (city) => validateRequired(city, l10n),
          ),
          second: TextFormField(
            controller: store.districtController,
            enabled: isEnabled,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.district),
            validator: (district) => validateRequired(district, l10n),
          ),
        ),
        TextFormField(
          controller: store.municipalityCodeController,
          enabled: isEnabled,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.ibge_city_code_optional,
            helperText: l10n.needed_to_issue_invoices,
          ),
          validator: (municipalityCode) =>
              validateMunicipalityCode(municipalityCode, l10n),
        ),
        TextFormField(
          controller: store.streetController,
          enabled: isEnabled,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.street),
          validator: (street) => validateRequired(street, l10n),
        ),
        FormFieldPairWidget(
          secondFlex: 2,
          first: TextFormField(
            controller: store.numberController,
            enabled: isEnabled,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.number),
            validator: (number) => validateRequired(number, l10n),
          ),
          second: TextFormField(
            controller: store.complementController,
            enabled: isEnabled,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => onSubmitted(),
            decoration: InputDecoration(labelText: l10n.complement_optional),
          ),
        ),
      ],
    );
  }
}
