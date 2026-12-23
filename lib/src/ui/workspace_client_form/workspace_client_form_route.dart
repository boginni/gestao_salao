import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../domain/dto/entities/file_owner_enum.dart';
import '../app/app_dependencies.dart';
import '../attached_files/controllers/attached_files_controller.dart';
import '../attached_files/controllers/attached_files_store.dart';
import '../client_sessions/controllers/client_sessions_controller.dart';
import '../client_sessions/controllers/client_sessions_store.dart';
import 'controllers/workspace_client_form_controller.dart';
import 'controllers/workspace_client_form_store.dart';
import 'entities/client_form_mode_enum.dart';
import 'pages/workspace_client_form_page.dart';

class WorkspaceClientCreationRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/clients/new';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['workspaceId']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceClientCreationRoute(
      workspaceId: params['workspaceId'],
    );
  }
}

class WorkspaceClientCreationRoute extends AppRoute {
  WorkspaceClientCreationRoute({
    required this.workspaceId,
  });

  final String? workspaceId;

  late final store = AppDependencies.stores.keep(
    WorkspaceClientFormStore.new,
    workspaceId: workspaceId,
  );

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceClientCreationRouteConfig.basePath}'
        '/${workspaceId ?? ''}/clients/new',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceClientFormPage(
      controller: WorkspaceClientFormController(
        AppDependencies.get(),
        store: store,
        mode: ClientFormModeEnum.creation,
        workspaceId: workspaceId,
        clientId: null,
      ),
    );
  }
}

class WorkspaceClientEditionRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/clients/:clientId/edit';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    final hasWorkspaceId = params['workspaceId']?.isNotEmpty ?? false;
    final hasClientId = params['clientId']?.isNotEmpty ?? false;

    return hasWorkspaceId && hasClientId;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceClientEditionRoute(
      workspaceId: params['workspaceId'],
      clientId: params['clientId'],
    );
  }
}

class WorkspaceClientEditionRoute extends AppRoute {
  WorkspaceClientEditionRoute({
    required this.workspaceId,
    required this.clientId,
  });

  final String? workspaceId;

  final String? clientId;

  late final store = AppDependencies.stores.keep(
    WorkspaceClientFormStore.new,
    workspaceId: workspaceId,
    itemId: clientId,
  );

  late final filesStore = AppDependencies.stores.keep(
    AttachedFilesStore.new,
    workspaceId: workspaceId,
    itemId: clientId,
  );

  late final sessionsStore = AppDependencies.stores.keep(
    ClientSessionsStore.new,
    workspaceId: workspaceId,
    itemId: clientId,
  );

  ClientSessionsController? sessionsController() {
    final workspaceId = this.workspaceId;
    final clientId = this.clientId;

    if (workspaceId == null || clientId == null) {
      return null;
    }

    return ClientSessionsController(
      AppDependencies.get(),
      store: sessionsStore,
      workspaceId: workspaceId,
      clientId: clientId,
    );
  }

  AttachedFilesController? filesController() {
    final workspaceId = this.workspaceId;
    final clientId = this.clientId;

    if (workspaceId == null || clientId == null) {
      return null;
    }

    return AttachedFilesController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: filesStore,
      workspaceId: workspaceId,
      owner: FileOwnerEnum.client,
      ownerId: clientId,
    );
  }

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceClientEditionRouteConfig.basePath}'
        '/${workspaceId ?? ''}/clients/${clientId ?? ''}/edit',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceClientFormPage(
      filesController: filesController(),
      sessionsController: sessionsController(),
      controller: WorkspaceClientFormController(
        AppDependencies.get(),
        store: store,
        mode: ClientFormModeEnum.edition,
        workspaceId: workspaceId,
        clientId: clientId,
      ),
    );
  }
}
