import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../entities/workspace_module_enum.dart';
import '../extensions/workspace_module_enum_extensions.dart';

/// One module in the Menu Drawer, filled like a navigation drawer's
/// destination when selected.
class WorkspaceModuleDestinationTile extends StatelessWidget {
  const WorkspaceModuleDestinationTile({
    super.key,
    required this.module,
    required this.isSelected,
    required this.onTap,
  });

  final WorkspaceModuleEnum module;

  final bool isSelected;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      selected: isSelected,
      onTap: onTap,
      shape: const StadiumBorder(),
      selectedTileColor: colorScheme.secondaryContainer,
      selectedColor: colorScheme.onSecondaryContainer,
      leading: Icon(isSelected ? module.selectedIcon : module.icon),
      title: Text(module.labelIn(context.l10n)),
    );
  }
}
