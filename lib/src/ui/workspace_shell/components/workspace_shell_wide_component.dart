import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../entities/workspace_module_enum.dart';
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
    this.drawerWidth = 300,
  });

  final WorkspaceEntity workspace;

  final WorkspaceModuleEnum module;

  final Widget moduleContent;

  final ValueChanged<WorkspaceModuleEnum> onSelectModule;

  final VoidCallback onSwitchWorkspace;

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
