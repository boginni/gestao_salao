import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/workspace_legal_entity_form_controller.dart';
import 'controllers/workspace_legal_entity_form_store.dart';
import 'entities/legal_entity_form_mode_enum.dart';
import 'pages/workspace_legal_entity_form_page.dart';

class WorkspaceLegalEntityCreationRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/legal-entities/new';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['workspaceId']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceLegalEntityCreationRoute(
      workspaceId: params['workspaceId'],
    );
  }
}

class WorkspaceLegalEntityCreationRoute extends AppRoute {
  WorkspaceLegalEntityCreationRoute({
    required this.workspaceId,
  });

  final String? workspaceId;

  late final store = AppDependencies.stores.keep(
    WorkspaceLegalEntityFormStore.new,
    workspaceId: workspaceId,
  );

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceLegalEntityCreationRouteConfig.basePath}'
        '/${workspaceId ?? ''}/legal-entities/new',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceLegalEntityFormPage(
      controller: WorkspaceLegalEntityFormController(
        AppDependencies.get(),
        store: store,
        mode: LegalEntityFormModeEnum.creation,
        workspaceId: workspaceId,
        legalEntityId: null,
      ),
    );
  }
}

class WorkspaceLegalEntityEditionRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/legal-entities/:legalEntityId/edit';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    final hasWorkspaceId = params['workspaceId']?.isNotEmpty ?? false;
    final hasLegalEntityId = params['legalEntityId']?.isNotEmpty ?? false;

    return hasWorkspaceId && hasLegalEntityId;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceLegalEntityEditionRoute(
      workspaceId: params['workspaceId'],
      legalEntityId: params['legalEntityId'],
    );
  }
}

class WorkspaceLegalEntityEditionRoute extends AppRoute {
  WorkspaceLegalEntityEditionRoute({
    required this.workspaceId,
    required this.legalEntityId,
  });

  final String? workspaceId;

  final String? legalEntityId;

  late final store = AppDependencies.stores.keep(
    WorkspaceLegalEntityFormStore.new,
    workspaceId: workspaceId,
    itemId: legalEntityId,
  );

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceLegalEntityEditionRouteConfig.basePath}'
        '/${workspaceId ?? ''}/legal-entities/${legalEntityId ?? ''}/edit',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceLegalEntityFormPage(
      controller: WorkspaceLegalEntityFormController(
        AppDependencies.get(),
        store: store,
        mode: LegalEntityFormModeEnum.edition,
        workspaceId: workspaceId,
        legalEntityId: legalEntityId,
      ),
    );
  }
}
