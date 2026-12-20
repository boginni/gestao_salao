import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';

class WorkspaceShellAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const WorkspaceShellAppBar({
    super.key,
    required this.workspace,
    required this.onSwitchWorkspace,
  });

  final WorkspaceEntity workspace;

  final VoidCallback onSwitchWorkspace;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppBar(
      title: Text(workspace.name),
      actions: [
        IconButton(
          tooltip: l10n.switch_workspace,
          icon: const Icon(Icons.swap_horiz),
          onPressed: onSwitchWorkspace,
        ),
      ],
    );
  }
}
