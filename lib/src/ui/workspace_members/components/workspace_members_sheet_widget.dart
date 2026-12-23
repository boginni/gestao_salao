import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/member_entity.dart';
import '../../../domain/dto/entities/member_role_enum.dart';
import '../extensions/member_role_enum_extensions.dart';
import 'workspace_member_options_menu.dart';

/// Every member but the owner has a menu to change the role or remove them.
class WorkspaceMembersSheetWidget extends StatelessWidget {
  const WorkspaceMembersSheetWidget({
    super.key,
    required this.members,
    required this.changingMemberUserId,
    required this.onChangeRole,
    required this.onRemove,
  });

  final List<MemberEntity> members;

  final String? changingMemberUserId;

  final void Function(MemberEntity member, MemberRoleEnum role) onChangeRole;

  final ValueChanged<MemberEntity> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAnyMemberChanging = changingMemberUserId != null;

    return AppSheetWidget(
      columns: [
        AppSheetColumnRecord(label: l10n.email, minWidth: 220, flex: 3),
        AppSheetColumnRecord(label: l10n.role, minWidth: 140),
        const AppSheetColumnRecord(label: '', minWidth: 64, flex: 0),
      ],
      rows: [
        for (final member in members)
          AppSheetRowRecord(
            cells: [
              Text(member.email),
              Text(member.role.labelIn(l10n)),
              if (member.role == MemberRoleEnum.owner)
                const SizedBox.shrink()
              else
                WorkspaceMemberOptionsMenu(
                  role: member.role,
                  isChanging: changingMemberUserId == member.userId,
                  canChange: isAnyMemberChanging == false,
                  onChangeRole: (role) => onChangeRole(member, role),
                  onRemove: () => onRemove(member),
                ),
            ],
          ),
      ],
    );
  }
}
