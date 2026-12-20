import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/member_entity.dart';
import '../../../domain/dto/entities/member_role_enum.dart';
import '../../../domain/failures/owner_member_is_protected_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import 'workspace_member_tile.dart';

/// A column without its own scroll: the admin module scrolls it with the
/// workspace section.
class WorkspaceMembersSuccessComponent extends StatelessWidget {
  const WorkspaceMembersSuccessComponent({
    super.key,
    required this.members,
    required this.changingMemberUserId,
    required this.memberChangeFailure,
    required this.onAddMember,
    required this.onChangeRole,
    required this.onRemove,
  });

  final List<MemberEntity> members;

  final String? changingMemberUserId;

  final Failure? memberChangeFailure;

  final VoidCallback onAddMember;

  final void Function(MemberEntity member, MemberRoleEnum role) onChangeRole;

  final ValueChanged<MemberEntity> onRemove;

  String memberChangeFailureText(Failure failure, AppLocalizations l10n) {
    return switch (failure) {
      OwnerMemberIsProtectedFailure() =>
        l10n.the_owner_cannot_be_changed_or_removed,
      WorkspaceAccessDeniedFailure() =>
        l10n.only_owners_and_administrators_can_manage_members,
      _ => l10n.could_not_change_the_member,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final memberChangeFailure = this.memberChangeFailure;
    final isAnyMemberChanging = changingMemberUserId != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.members, style: theme.textTheme.titleLarge),
            ),
            FilledButton.icon(
              onPressed: onAddMember,
              icon: const Icon(Icons.person_add_outlined),
              label: Text(l10n.add_member),
            ),
          ],
        ),
        if (memberChangeFailure != null)
          Text(
            memberChangeFailureText(memberChangeFailure, l10n),
            style: TextStyle(color: theme.colorScheme.error),
          ),
        Card.outlined(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final member in members)
                WorkspaceMemberTile(
                  member: member,
                  isChanging: changingMemberUserId == member.userId,
                  canChange: !isAnyMemberChanging,
                  onChangeRole: (role) => onChangeRole(member, role),
                  onRemove: () => onRemove(member),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
