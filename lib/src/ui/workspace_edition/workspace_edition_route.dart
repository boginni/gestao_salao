import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/workspace_edition_controller.dart';
import 'controllers/workspace_edition_store.dart';
import 'pages/workspace_edition_page.dart';

class WorkspaceEditionRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/edit';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['workspaceId']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceEditionRoute(workspaceId: params['workspaceId']);
  }
}

class WorkspaceEditionRoute extends AppRoute {
  WorkspaceEditionRoute({
    required this.workspaceId,
  });

  final String? workspaceId;

  late final store = AppDependencies.stores.keep(
    WorkspaceEditionStore.new,
    workspaceId: workspaceId,
  );

  @override
  String toPath() => Uri(
    path: '/${WorkspaceEditionRouteConfig.basePath}/${workspaceId ?? ''}/edit',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceEditionPage(
      controller: WorkspaceEditionController(
        AppDependencies.get(),
        store: store,
        workspaceId: workspaceId,
      ),
    );
  }
}
