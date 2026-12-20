import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/workspace_creation_controller.dart';
import 'controllers/workspace_creation_store.dart';
import 'pages/workspace_creation_page.dart';

class WorkspaceCreationRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces/new';

  @override
  final fullPath = '/$basePath';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceCreationRoute();
  }
}

class WorkspaceCreationRoute extends AppRoute {
  WorkspaceCreationRoute();

  late final store = AppDependencies.stores.keep(WorkspaceCreationStore.new);

  @override
  String toPath() => Uri(
    path: '/${WorkspaceCreationRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceCreationPage(
      controller: WorkspaceCreationController(
        AppDependencies.get(),
        store: store,
      ),
    );
  }
}
