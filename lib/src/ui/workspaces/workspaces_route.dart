import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/workspaces_controller.dart';
import 'controllers/workspaces_store.dart';
import 'pages/workspaces_page.dart';

class WorkspacesRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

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
    return WorkspacesRoute();
  }
}

class WorkspacesRoute extends AppRoute {
  WorkspacesRoute();

  late final store = AppDependencies.stores.keep(WorkspacesStore.new);

  @override
  String toPath() => Uri(
    path: '/${WorkspacesRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspacesPage(
      controller: WorkspacesController(
        AppDependencies.get(),
        store: store,
      ),
    );
  }
}
