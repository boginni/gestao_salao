import 'dart:math';

import 'package:flutter/material.dart';

import '../../debug/debug_fill_button.dart';
import '../../debug/random_field_values_synthesizer.dart';
import '../controllers/workspace_client_form_store.dart';

class WorkspaceClientFormRandomFillButton extends StatelessWidget {
  const WorkspaceClientFormRandomFillButton({
    super.key,
    required this.store,
  });

  final WorkspaceClientFormStore store;

  void fill() {
    final synthesizer = RandomFieldValuesSynthesizer(Random());

    store.nameController.text = synthesizer.personName();
    store.cpfController.text = synthesizer.cpf();
    store.emailController.text = synthesizer.email();
    store.phoneController.text = synthesizer.phone();
  }

  @override
  Widget build(BuildContext context) {
    return DebugFillButton(onFill: fill);
  }
}
