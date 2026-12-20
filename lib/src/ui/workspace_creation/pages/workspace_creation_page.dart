import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../components/workspace_creation_random_fill_button.dart';
import '../components/workspace_creation_form_component.dart';
import '../controllers/workspace_creation_controller.dart';

class WorkspaceCreationPage extends StatefulWidget {
  const WorkspaceCreationPage({
    super.key,
    required this.controller,
  });

  final WorkspaceCreationController controller;

  @override
  State<WorkspaceCreationPage> createState() => _WorkspaceCreationPageState();
}

class _WorkspaceCreationPageState extends State<WorkspaceCreationPage> {
  WorkspaceCreationController get controller => widget.controller;

  void openWorkspace(WorkspaceEntity workspace) {
    context.goToRoute(
      WorkspaceShellRoute(
        workspaceId: workspace.id,
        module: WorkspaceModuleEnum.dashboard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [WorkspaceCreationRandomFillButton(store: controller.store)],
        title: Text(context.l10n.create_workspace),
      ),
      body: ListenableBuilder(
        listenable: controller.store,
        builder: (context, child) {
          return WorkspaceCreationFormComponent(
            store: controller.store,
            onCreate: () => controller.create(onCreated: openWorkspace),
          );
        },
      ),
    );
  }
}
