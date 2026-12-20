import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import 'pages/workspace_unknown_module_page.dart';
import 'workspace_shell_route.dart';

/// Registered after the shell, so it only gets names no module has.
class WorkspaceUnknownModuleRouteConfig extends AppRouteConfig {
  @override
  final fullPath =
      '/${WorkspaceShellRouteConfig.basePath}/:workspaceId/:moduleName';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceUnknownModuleRoute(
      workspaceId: params['workspaceId'],
      moduleName: params['moduleName'],
    );
  }
}

class WorkspaceUnknownModuleRoute extends AppRoute {
  WorkspaceUnknownModuleRoute({
    required this.workspaceId,
    required this.moduleName,
  });

  final String? workspaceId;

  final String? moduleName;

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceShellRouteConfig.basePath}/${workspaceId ?? ''}/${moduleName ?? ''}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return const WorkspaceUnknownModulePage();
  }
}
