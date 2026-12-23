import 'dart:math';

import 'package:flutter/material.dart';

import '../../../domain/dto/entities/tax_regime_enum.dart';
import '../../debug/debug_fill_button.dart';
import '../../debug/random_field_values_synthesizer.dart';
import '../controllers/workspace_legal_entity_form_store.dart';

class WorkspaceLegalEntityFormRandomFillButton extends StatelessWidget {
  const WorkspaceLegalEntityFormRandomFillButton({
    super.key,
    required this.store,
  });

  final WorkspaceLegalEntityFormStore store;

  void fill() {
    final synthesizer = RandomFieldValuesSynthesizer(Random());
    final address = synthesizer.address();

    store.cnpjController.text = synthesizer.cnpj();
    store.legalNameController.text = synthesizer.legalName();
    store.tradeNameController.text = synthesizer.salonName();
    store.municipalRegistrationController.text = synthesizer
        .municipalRegistration();
    store.taxRegime = synthesizer.oneOf(TaxRegimeEnum.values);
    store.postalCodeController.text = address.postalCode;
    store.streetController.text = address.street;
    store.numberController.text = address.number;
    store.complementController.text = address.complement;
    store.districtController.text = address.district;
    store.cityController.text = address.city;
    store.municipalityCodeController.text = address.municipalityCode;
    store.stateController.text = address.state;
  }

  @override
  Widget build(BuildContext context) {
    return DebugFillButton(onFill: fill);
  }
}
