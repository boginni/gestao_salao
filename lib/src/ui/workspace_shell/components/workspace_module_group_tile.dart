import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../entities/workspace_module_enum.dart';
import '../entities/workspace_module_group_enum.dart';
import '../extensions/workspace_module_enum_extensions.dart';
import 'workspace_module_destination_tile.dart';

/// A group of modules in the Menu Drawer. Open when the user left it open or
/// when one of its modules is the one shown.
class WorkspaceModuleGroupTile extends StatelessWidget {
  const WorkspaceModuleGroupTile({
    super.key,
    required this.group,
    required this.selectedModule,
    required this.isExpanded,
    required this.onExpansionChanged,
    required this.onSelectModule,
  });

  final WorkspaceModuleGroupEnum group;

  final WorkspaceModuleEnum selectedModule;

  final bool isExpanded;

  final ValueChanged<bool> onExpansionChanged;

  final ValueChanged<WorkspaceModuleEnum> onSelectModule;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groupModules = WorkspaceModuleEnum.values.where(
      (module) => module.group == group,
    );
    final isSelectedModuleInGroup = selectedModule.group == group;

    return ExpansionTile(
      initiallyExpanded: isExpanded || isSelectedModuleInGroup,
      onExpansionChanged: onExpansionChanged,
      shape: const Border(),
      collapsedShape: const Border(),
      leading: Icon(group.icon),
      title: Text(group.labelIn(l10n)),
      childrenPadding: const EdgeInsets.only(left: 16),
      children: [
        for (final module in groupModules)
          WorkspaceModuleDestinationTile(
            module: module,
            isSelected: module == selectedModule,
            onTap: () => onSelectModule(module),
          ),
      ],
    );
  }
}
