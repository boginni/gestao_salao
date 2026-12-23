import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../entities/workspace_module_enum.dart';
import '../entities/workspace_module_group_enum.dart';
import 'workspace_navigation_drawer_widget.dart';
import 'workspace_shell_app_bar.dart';

class WorkspaceShellWideComponent extends StatelessWidget {
  const WorkspaceShellWideComponent({
    super.key,
    required this.workspace,
    required this.module,
    required this.moduleContent,
    required this.onSelectModule,
    required this.onSwitchWorkspace,
    required this.expandedModuleGroups,
    required this.onModuleGroupExpansionChanged,
    this.drawerWidth = 300,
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

  final double drawerWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WorkspaceShellAppBar(
        workspace: workspace,
        onSwitchWorkspace: onSwitchWorkspace,
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: drawerWidth,
            child: WorkspaceNavigationDrawerWidget(
              workspace: workspace,
              selectedModule: module,
              onSelectModule: onSelectModule,
              expandedModuleGroups: expandedModuleGroups,
              onModuleGroupExpansionChanged: onModuleGroupExpansionChanged,
            ),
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
