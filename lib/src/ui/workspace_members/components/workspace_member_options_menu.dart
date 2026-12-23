import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/member_role_enum.dart';

/// Change a member's role or remove them; a spinner while that runs.
class WorkspaceMemberOptionsMenu extends StatelessWidget {
  const WorkspaceMemberOptionsMenu({
    super.key,
    required this.role,
    required this.isChanging,
    required this.canChange,
    required this.onChangeRole,
    required this.onRemove,
  });

  final MemberRoleEnum role;

  /// This member's change is running.
  final bool isChanging;

  /// False while another member's change runs.
  final bool canChange;

  final ValueChanged<MemberRoleEnum> onChangeRole;

  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (isChanging) {
      return const SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return MenuAnchor(
      menuChildren: [
        if (role == MemberRoleEnum.worker)
          MenuItemButton(
            leadingIcon: const Icon(Icons.admin_panel_settings_outlined),
            onPressed: () => onChangeRole(MemberRoleEnum.admin),
            child: Text(l10n.make_administrator),
          ),
        if (role == MemberRoleEnum.admin)
          MenuItemButton(
            leadingIcon: const Icon(Icons.badge_outlined),
            onPressed: () => onChangeRole(MemberRoleEnum.worker),
            child: Text(l10n.make_professional),
          ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.person_remove_outlined),
          onPressed: onRemove,
          child: Text(l10n.remove),
        ),
      ],
      builder: (context, menu, child) {
        return IconButton(
          tooltip: l10n.member_options,
          icon: const Icon(Icons.more_vert),
          onPressed: canChange
              ? () => menu.isOpen ? menu.close() : menu.open()
              : null,
        );
      },
    );
  }
}
