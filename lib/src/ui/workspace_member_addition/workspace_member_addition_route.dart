import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/workspace_member_addition_controller.dart';
import 'controllers/workspace_member_addition_store.dart';
import 'pages/workspace_member_addition_page.dart';

class WorkspaceMemberAdditionRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/members/new';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['workspaceId']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceMemberAdditionRoute(workspaceId: params['workspaceId']);
  }
}

class WorkspaceMemberAdditionRoute extends AppRoute {
  WorkspaceMemberAdditionRoute({
    required this.workspaceId,
  });

  final String? workspaceId;

  late final store = AppDependencies.stores.keep(
    WorkspaceMemberAdditionStore.new,
    workspaceId: workspaceId,
  );

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceMemberAdditionRouteConfig.basePath}/${workspaceId ?? ''}/members/new',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceMemberAdditionPage(
      controller: WorkspaceMemberAdditionController(
        AppDependencies.get(),
        store: store,
        workspaceId: workspaceId,
      ),
    );
  }
}
