import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/member_role_enum.dart';
import '../../../domain/failures/member_already_exists_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../workspace_members/extensions/member_role_enum_extensions.dart';
import '../controllers/workspace_member_addition_store.dart';

class WorkspaceMemberAdditionFormComponent extends StatelessWidget {
  const WorkspaceMemberAdditionFormComponent({
    super.key,
    required this.store,
    required this.onAdd,
    this.maxWidth = 560,
  });

  final WorkspaceMemberAdditionStore store;

  final VoidCallback onAdd;

  final double maxWidth;

  String? validateEmail(String? email, AppLocalizations l10n) {
    final trimmedEmail = (email ?? '').trim();
    final isEmailValid =
        trimmedEmail.contains('@') && !trimmedEmail.contains(' ');

    return isEmailValid ? null : l10n.enter_a_valid_email;
  }

  String additionFailureMessage(AppLocalizations l10n) {
    return switch (store.additionFailure) {
      MemberAlreadyExistsFailure() => l10n.x_is_already_a_member(
        store.emailController.text.trim(),
      ),
      WorkspaceAccessDeniedFailure() =>
        l10n.only_owners_and_administrators_can_manage_members,
      _ => l10n.could_not_add_the_member,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasAdditionFailed = store.additionFailure != null;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Form(
          key: store.formKey,
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                controller: store.emailController,
                enabled: !store.isSaving,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: l10n.email),
                validator: (email) => validateEmail(email, l10n),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: store.nameController,
                enabled: !store.isSaving,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.name_optional,
                  helperText: l10n.their_email_is_used_when_left_empty,
                ),
              ),
              const SizedBox(height: 24),
              Text(l10n.role, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<MemberRoleEnum>(
                segments: [
                  for (final role in MemberRoleEnum.givenToNewMembers)
                    ButtonSegment(value: role, label: Text(role.labelIn(l10n))),
                ],
                selected: {store.role},
                onSelectionChanged: store.isSaving
                    ? null
                    : (roles) => store.role = roles.single,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.administrators_also_add_members_professionals_use_the_rest,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              if (hasAdditionFailed) ...[
                Text(
                  additionFailureMessage(l10n),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                const SizedBox(height: 16),
              ],
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  onPressed: store.isSaving ? null : onAdd,
                  child: Text(l10n.add_member),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
