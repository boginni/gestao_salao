import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../../settings/components/settings_dialog_view.dart';
import '../../settings/settings_route.dart';
import '../../workspace_creation/workspace_creation_route.dart';
import '../../workspace_shell/entities/workspace_module_enum.dart';
import '../../workspace_shell/workspace_shell_route.dart';
import '../components/workspaces_empty_component.dart';
import '../components/workspaces_failure_component.dart';
import '../components/workspaces_success_component.dart';
import '../controllers/workspaces_controller.dart';
import '../controllers/workspaces_store.dart';

class WorkspacesPage extends StatefulWidget {
  const WorkspacesPage({
    super.key,
    required this.controller,
  });

  final WorkspacesController controller;

  @override
  State<WorkspacesPage> createState() => _WorkspacesPageState();
}

class _WorkspacesPageState extends State<WorkspacesPage> {
  WorkspacesController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openWorkspace(WorkspaceEntity workspace) {
    context.goToRoute(
      WorkspaceShellRoute(
        workspaceId: workspace.id,
        module: WorkspaceModuleEnum.dashboard,
      ),
    );
  }

  void openSettings() {
    showDialog<void>(
      context: context,
      builder: (context) {
        final settingsRoute = SettingsRoute();

        return SettingsDialogView(
          controller: settingsRoute.controller,
          authSettings: settingsRoute.authSettings,
        );
      },
    );
  }

  void openWorkspaceCreation() {
    context.pushRoute(WorkspaceCreationRoute());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.workspaces),
        actions: [
          IconButton(
            tooltip: l10n.create_workspace,
            icon: const Icon(Icons.add),
            onPressed: openWorkspaceCreation,
          ),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: openSettings,
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: controller.store,
        builder: (context, state, child) {
          return switch (state) {
            WorkspacesStoreInitialState() => const Offstage(),
            WorkspacesStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            WorkspacesStoreEmptyState() => WorkspacesEmptyComponent(
              onCreateWorkspace: openWorkspaceCreation,
            ),
            WorkspacesStoreSuccessState(:final workspaces) =>
              WorkspacesSuccessComponent(
                workspaces: workspaces,
                onOpenWorkspace: openWorkspace,
              ),
            WorkspacesStoreFailureState() => WorkspacesFailureComponent(
              onTryAgain: controller.loadWorkspaces,
            ),
          };
        },
      ),
    );
  }
}
