import 'package:app_design_system/app_design_system.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../workspaces/workspaces_route.dart';
import '../components/workspace_shell_failure_component.dart';
import '../components/workspace_shell_phone_component.dart';
import '../components/workspace_shell_rail_component.dart';
import '../components/workspace_shell_wide_component.dart';
import '../controllers/workspace_shell_controller.dart';
import '../controllers/workspace_shell_store.dart';
import '../entities/workspace_module_enum.dart';
import '../workspace_shell_route.dart';

class WorkspaceShellPage extends StatefulWidget {
  const WorkspaceShellPage({
    super.key,
    required this.controller,
    required this.module,
    required this.moduleContent,
  });

  final WorkspaceShellController controller;

  final WorkspaceModuleEnum module;

  /// What the selected module shows, next to its navigation. Each module
  /// keeps its own, so switching back finds it as it was left.
  final Widget moduleContent;

  @override
  State<WorkspaceShellPage> createState() => _WorkspaceShellPageState();
}

class _WorkspaceShellPageState extends State<WorkspaceShellPage> {
  WorkspaceShellController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.init();
      },
    );
  }

  void openModule(WorkspaceModuleEnum module) {
    context.goToRoute(
      WorkspaceShellRoute(
        workspaceId: controller.workspaceId,
        module: module,
      ),
    );
  }

  void openWorkspaces() {
    context.goToRoute(WorkspacesRoute());
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller.store,
      builder: (context, state, child) {
        return switch (state) {
          WorkspaceShellStoreInitialState() => const Scaffold(),
          WorkspaceShellStoreLoadingState() => const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          ),
          WorkspaceShellStoreFailureState(:final failure) =>
            WorkspaceShellFailureComponent(
              failure: failure,
              onSwitchWorkspace: openWorkspaces,
            ),
          WorkspaceShellStoreSuccessState(:final workspace) =>
            ResponsiveLayoutWidget(
              phone: (context) {
                return WorkspaceShellPhoneComponent(
                  workspace: workspace,
                  module: widget.module,
                  moduleContent: widget.moduleContent,
                  onSelectModule: openModule,
                  onSwitchWorkspace: openWorkspaces,
                  expandedModuleGroups: controller.store.expandedModuleGroups,
                  onModuleGroupExpansionChanged:
                      controller.store.setModuleGroupExpanded,
                );
              },
              tablet: (context) {
                return WorkspaceShellRailComponent(
                  workspace: workspace,
                  module: widget.module,
                  moduleContent: widget.moduleContent,
                  onSelectModule: openModule,
                  onSwitchWorkspace: openWorkspaces,
                  expandedModuleGroups: controller.store.expandedModuleGroups,
                  onModuleGroupExpansionChanged:
                      controller.store.setModuleGroupExpanded,
                );
              },
              desktop: (context) {
                return WorkspaceShellWideComponent(
                  workspace: workspace,
                  module: widget.module,
                  moduleContent: widget.moduleContent,
                  onSelectModule: openModule,
                  onSwitchWorkspace: openWorkspaces,
                  expandedModuleGroups: controller.store.expandedModuleGroups,
                  onModuleGroupExpansionChanged:
                      controller.store.setModuleGroupExpanded,
                );
              },
            ),
        };
      },
    );
  }
}
