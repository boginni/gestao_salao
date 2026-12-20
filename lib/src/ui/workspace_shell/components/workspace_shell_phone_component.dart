import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../entities/workspace_module_enum.dart';
import 'workspace_navigation_drawer_widget.dart';
import 'workspace_shell_app_bar.dart';

class WorkspaceShellPhoneComponent extends StatelessWidget {
  const WorkspaceShellPhoneComponent({
    super.key,
    required this.workspace,
    required this.module,
    required this.moduleContent,
    required this.onSelectModule,
    required this.onSwitchWorkspace,
  });

  final WorkspaceEntity workspace;

  final WorkspaceModuleEnum module;

  final Widget moduleContent;

  final ValueChanged<WorkspaceModuleEnum> onSelectModule;

  final VoidCallback onSwitchWorkspace;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WorkspaceShellAppBar(
        workspace: workspace,
        onSwitchWorkspace: onSwitchWorkspace,
      ),
      drawer: WorkspaceNavigationDrawerWidget(
        workspace: workspace,
        selectedModule: module,
        onSelectModule: onSelectModule,
      ),
      body: moduleContent,
    );
  }
}
