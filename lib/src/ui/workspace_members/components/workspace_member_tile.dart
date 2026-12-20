import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/member_entity.dart';
import '../../../domain/dto/entities/member_role_enum.dart';
import '../extensions/member_role_enum_extensions.dart';
import 'workspace_member_options_menu.dart';

class WorkspaceMemberTile extends StatelessWidget {
  const WorkspaceMemberTile({
    super.key,
    required this.member,
    required this.isChanging,
    required this.canChange,
    required this.onChangeRole,
    required this.onRemove,
  });

  final MemberEntity member;

  final bool isChanging;

  final bool canChange;

  final ValueChanged<MemberRoleEnum> onChangeRole;

  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isOwner = member.role == MemberRoleEnum.owner;

    return ListTile(
      leading: const Icon(Icons.person_outline),
      title: Text(member.email),
      subtitle: Text(member.role.labelIn(context.l10n)),
      trailing: isOwner
          ? null
          : WorkspaceMemberOptionsMenu(
              role: member.role,
              isChanging: isChanging,
              canChange: canChange,
              onChangeRole: onChangeRole,
              onRemove: onRemove,
            ),
    );
  }
}
