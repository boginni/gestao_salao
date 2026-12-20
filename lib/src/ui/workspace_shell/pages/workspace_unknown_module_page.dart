import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../domain/failures/invalid_route_params_failure.dart';
import '../../workspaces/workspaces_route.dart';
import '../components/workspace_shell_failure_component.dart';

/// An address naming no module, such as `/workspaces/<id>/nothing`.
class WorkspaceUnknownModulePage extends StatelessWidget {
  const WorkspaceUnknownModulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return WorkspaceShellFailureComponent(
      failure: InvalidRouteParamsFailure(StackTrace.current),
      onSwitchWorkspace: () => context.goToRoute(WorkspacesRoute()),
    );
  }
}
