import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';

class WorkspaceShellAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const WorkspaceShellAppBar({
    super.key,
    required this.workspace,
    required this.onSwitchWorkspace,
    this.elevation = 4,
  });

  final WorkspaceEntity workspace;

  final VoidCallback onSwitchWorkspace;

  /// Casts a shadow over the module content below.
  final double elevation;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return AppBar(
      elevation: elevation,
      scrolledUnderElevation: elevation,
      shadowColor: colorScheme.shadow,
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
