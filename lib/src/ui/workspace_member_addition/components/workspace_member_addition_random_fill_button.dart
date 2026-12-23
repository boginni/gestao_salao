import 'dart:math';

import 'package:flutter/material.dart';

import '../../../domain/dto/entities/member_role_enum.dart';
import '../../debug/debug_fill_button.dart';
import '../../debug/random_field_values_synthesizer.dart';
import '../controllers/workspace_member_addition_store.dart';

/// The email is at `example.com`, so nobody receives the invite, but adding
/// it still creates a real Firebase account.
class WorkspaceMemberAdditionRandomFillButton extends StatelessWidget {
  const WorkspaceMemberAdditionRandomFillButton({
    super.key,
    required this.store,
  });

  final WorkspaceMemberAdditionStore store;

  void fill() {
    final synthesizer = RandomFieldValuesSynthesizer(Random());

    store.emailController.text = synthesizer.email();
    store.nameController.text = synthesizer.personName();
    store.role = synthesizer.oneOf(MemberRoleEnum.givenToNewMembers);
  }

  @override
  Widget build(BuildContext context) {
    return DebugFillButton(onFill: fill);
  }
}
