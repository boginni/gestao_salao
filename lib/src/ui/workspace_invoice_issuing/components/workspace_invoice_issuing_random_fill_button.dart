import 'dart:math';

import 'package:flutter/material.dart';

import '../../debug/debug_fill_button.dart';
import '../../debug/random_field_values_synthesizer.dart';
import '../controllers/workspace_invoice_issuing_store.dart';

/// Picks a random legal entity, client and service among those offered.
class WorkspaceInvoiceIssuingRandomFillButton extends StatelessWidget {
  const WorkspaceInvoiceIssuingRandomFillButton({
    super.key,
    required this.store,
  });

  final WorkspaceInvoiceIssuingStore store;

  void fill() {
    final state = store.state;

    if (state is! WorkspaceInvoiceIssuingStoreSuccessState) {
      return;
    }

    final synthesizer = RandomFieldValuesSynthesizer(Random());
    final options = state.options;
    final hasEveryOption =
        options.legalEntities.isNotEmpty &&
        options.clients.isNotEmpty &&
        options.services.isNotEmpty;

    if (hasEveryOption == false) {
      return;
    }

    store.legalEntityId = synthesizer.oneOf(options.legalEntities).id;
    store.clientId = synthesizer.oneOf(options.clients).id;
    store.serviceId = synthesizer.oneOf(options.services).id;
  }

  @override
  Widget build(BuildContext context) {
    return DebugFillButton(onFill: fill);
  }
}
