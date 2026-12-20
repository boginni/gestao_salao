import 'dart:math';

import 'package:flutter/material.dart';

import '../../debug/debug_fill_button.dart';
import '../../debug/random_field_values_synthesizer.dart';
import '../controllers/workspace_creation_store.dart';

class WorkspaceCreationRandomFillButton extends StatelessWidget {
  const WorkspaceCreationRandomFillButton({
    super.key,
    required this.store,
  });

  final WorkspaceCreationStore store;

  void fill() {
    final synthesizer = RandomFieldValuesSynthesizer(Random());

    store.nameController.text = synthesizer.salonName();
    store.addressController.text = synthesizer.address().toLine();
  }

  @override
  Widget build(BuildContext context) {
    return DebugFillButton(onFill: fill);
  }
}
