import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../entities/workspace_module_enum.dart';
import '../entities/workspace_module_group_enum.dart';
import '../extensions/workspace_module_enum_extensions.dart';
import 'workspace_navigation_drawer_widget.dart';
import 'workspace_shell_app_bar.dart';

class WorkspaceShellRailComponent extends StatelessWidget {
  const WorkspaceShellRailComponent({
    super.key,
    required this.workspace,
    required this.module,
    required this.moduleContent,
    required this.onSelectModule,
    required this.onSwitchWorkspace,
    required this.expandedModuleGroups,
    required this.onModuleGroupExpansionChanged,
  });

  final WorkspaceEntity workspace;

  final WorkspaceModuleEnum module;

  final Widget moduleContent;

  final ValueChanged<WorkspaceModuleEnum> onSelectModule;

  final VoidCallback onSwitchWorkspace;

  final Set<WorkspaceModuleGroupEnum> expandedModuleGroups;

  final void Function(
    WorkspaceModuleGroupEnum group, {
    required bool isExpanded,
  })
  onModuleGroupExpansionChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const modules = WorkspaceModuleEnum.values;

    return Scaffold(
      appBar: WorkspaceShellAppBar(
        workspace: workspace,
        onSwitchWorkspace: onSwitchWorkspace,
      ),
      drawer: WorkspaceNavigationDrawerWidget(
        workspace: workspace,
        selectedModule: module,
        onSelectModule: onSelectModule,
        expandedModuleGroups: expandedModuleGroups,
        onModuleGroupExpansionChanged: onModuleGroupExpansionChanged,
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NavigationRail(
            scrollable: true,
            labelType: NavigationRailLabelType.all,
            selectedIndex: modules.indexOf(module),
            onDestinationSelected: (index) => onSelectModule(modules[index]),
            destinations: [
              for (final module in modules)
                NavigationRailDestination(
                  icon: Icon(module.icon),
                  selectedIcon: Icon(module.selectedIcon),
                  label: Text(module.labelIn(l10n)),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: moduleContent,
          ),
        ],
      ),
    );
  }
}
