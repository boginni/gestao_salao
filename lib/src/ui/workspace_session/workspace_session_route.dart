import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../domain/dto/entities/file_owner_enum.dart';
import '../app/app_dependencies.dart';
import '../attached_files/controllers/attached_files_controller.dart';
import '../attached_files/controllers/attached_files_store.dart';
import 'controllers/workspace_session_controller.dart';
import 'controllers/workspace_session_store.dart';
import 'pages/workspace_session_page.dart';

class WorkspaceSessionRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/sessions/:sessionId';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    final hasWorkspaceId = params['workspaceId']?.isNotEmpty ?? false;
    final hasSessionId = params['sessionId']?.isNotEmpty ?? false;

    return hasWorkspaceId && hasSessionId;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceSessionRoute(
      workspaceId: params['workspaceId'],
      sessionId: params['sessionId'],
    );
  }
}

class WorkspaceSessionRoute extends AppRoute {
  WorkspaceSessionRoute({
    required this.workspaceId,
    required this.sessionId,
  });

  final String? workspaceId;

  final String? sessionId;

  late final store = AppDependencies.stores.keep(
    WorkspaceSessionStore.new,
    workspaceId: workspaceId,
    itemId: sessionId,
  );

  late final filesStore = AppDependencies.stores.keep(
    AttachedFilesStore.new,
    workspaceId: workspaceId,
    itemId: sessionId,
  );

  AttachedFilesController? filesController() {
    final workspaceId = this.workspaceId;
    final sessionId = this.sessionId;

    if (workspaceId == null || sessionId == null) {
      return null;
    }

    return AttachedFilesController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: filesStore,
      workspaceId: workspaceId,
      owner: FileOwnerEnum.session,
      ownerId: sessionId,
    );
  }

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceSessionRouteConfig.basePath}'
        '/${workspaceId ?? ''}/sessions/${sessionId ?? ''}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceSessionPage(
      controller: WorkspaceSessionController(
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
        workspaceId: workspaceId,
        sessionId: sessionId,
      ),
      filesController: filesController(),
    );
  }
}
