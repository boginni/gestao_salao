import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../../debug/debug_prototypes_tile.dart';
import '../entities/workspace_module_enum.dart';
import '../entities/workspace_module_group_enum.dart';
import '../entities/workspace_module_section_enum.dart';
import '../extensions/workspace_module_enum_extensions.dart';
import 'workspace_module_destination_tile.dart';
import 'workspace_module_group_tile.dart';

/// The Menu Drawer: the workspace's modules by section, a group of modules
/// as one expandable tile, then the user's own pages.
class WorkspaceNavigationDrawerWidget extends StatelessWidget {
  const WorkspaceNavigationDrawerWidget({
    super.key,
    required this.workspace,
    required this.selectedModule,
    required this.onSelectModule,
    required this.expandedModuleGroups,
    required this.onModuleGroupExpansionChanged,
  });

  final WorkspaceEntity workspace;

  final WorkspaceModuleEnum selectedModule;

  final ValueChanged<WorkspaceModuleEnum> onSelectModule;

  final Set<WorkspaceModuleGroupEnum> expandedModuleGroups;

  final void Function(
    WorkspaceModuleGroupEnum group, {
    required bool isExpanded,
  })
  onModuleGroupExpansionChanged;

  bool isFirstOfSection(
    WorkspaceModuleEnum module,
    WorkspaceModuleSectionEnum section,
  ) {
    final firstOfSection = WorkspaceModuleEnum.values
        .where((candidate) => candidate.section == section)
        .firstOrNull;

    return module == firstOfSection;
  }

  bool isFirstOfGroup(WorkspaceModuleEnum module) {
    final group = module.group;
    final firstOfGroup = WorkspaceModuleEnum.values
        .where((candidate) => candidate.group == group)
        .firstOrNull;

    return group != null && module == firstOfGroup;
  }

  void selectModule(BuildContext context, WorkspaceModuleEnum module) {
    Scaffold.maybeOf(context)?.closeDrawer();
    onSelectModule(module);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(l10n.menu_drawer, style: textTheme.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                workspace.name,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),

            for (final module in WorkspaceModuleEnum.values) ...[
              if (isFirstOfSection(
                module,
                WorkspaceModuleSectionEnum.administration,
              ))
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    l10n.administration,
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (isFirstOfSection(
                module,
                WorkspaceModuleSectionEnum.personal,
              ))
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Divider(),
                ),
              if (module.group == null)
                WorkspaceModuleDestinationTile(
                  module: module,
                  isSelected: module == selectedModule,
                  onTap: () => selectModule(context, module),
                ),
              if (isFirstOfGroup(module))
                WorkspaceModuleGroupTile(
                  group: module.group!,
                  selectedModule: selectedModule,
                  isExpanded: expandedModuleGroups.contains(module.group),
                  onExpansionChanged: (isExpanded) =>
                      onModuleGroupExpansionChanged(
                        module.group!,
                        isExpanded: isExpanded,
                      ),
                  onSelectModule: (module) => selectModule(context, module),
                ),
            ],

            const DebugPrototypesTile(),
          ],
        ),
      ),
    );
  }
}
