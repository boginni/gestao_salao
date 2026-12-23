import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../../domain/dto/entities/file_owner_enum.dart';
import '../app/app_dependencies.dart';
import '../attached_files/controllers/attached_files_controller.dart';
import '../attached_files/controllers/attached_files_store.dart';
import 'controllers/workspace_catalog_item_form_controller.dart';
import 'controllers/workspace_catalog_item_form_store.dart';
import 'entities/catalog_item_form_mode_enum.dart';
import 'pages/workspace_catalog_item_form_page.dart';

class WorkspaceCatalogItemCreationRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/catalog-items/new';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    final hasWorkspaceId = params['workspaceId']?.isNotEmpty ?? false;
    final hasKind =
        CatalogItemKindEnum.values.asNameMap()[params['kind']] != null;

    return hasWorkspaceId && hasKind;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceCatalogItemCreationRoute(
      workspaceId: params['workspaceId'],
      kind: CatalogItemKindEnum.values.asNameMap()[params['kind']],
    );
  }
}

/// [kind] comes in the query (`?kind=product`): a missing or unknown one
/// shows the page's failure.
class WorkspaceCatalogItemCreationRoute extends AppRoute {
  WorkspaceCatalogItemCreationRoute({
    required this.workspaceId,
    required this.kind,
  });

  final String? workspaceId;

  final CatalogItemKindEnum? kind;

  late final store = AppDependencies.stores.keep(
    WorkspaceCatalogItemFormStore.new,
    workspaceId: workspaceId,
    itemId: 'new-${kind?.name ?? ''}',
  );

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceCatalogItemCreationRouteConfig.basePath}'
        '/${workspaceId ?? ''}/catalog-items/new',
    queryParameters: {'kind': kind?.name ?? ''},
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceCatalogItemFormPage(
      controller: WorkspaceCatalogItemFormController(
        AppDependencies.get(),
        store: store,
        mode: CatalogItemFormModeEnum.creation,
        workspaceId: workspaceId,
        catalogItemId: null,
        kind: kind,
      ),
    );
  }
}

class WorkspaceCatalogItemEditionRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/catalog-items/:catalogItemId/edit';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    final hasWorkspaceId = params['workspaceId']?.isNotEmpty ?? false;
    final hasCatalogItemId = params['catalogItemId']?.isNotEmpty ?? false;

    return hasWorkspaceId && hasCatalogItemId;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceCatalogItemEditionRoute(
      workspaceId: params['workspaceId'],
      catalogItemId: params['catalogItemId'],
    );
  }
}

/// The kind comes from the loaded item.
class WorkspaceCatalogItemEditionRoute extends AppRoute {
  WorkspaceCatalogItemEditionRoute({
    required this.workspaceId,
    required this.catalogItemId,
  });

  final String? workspaceId;

  final String? catalogItemId;

  late final store = AppDependencies.stores.keep(
    WorkspaceCatalogItemFormStore.new,
    workspaceId: workspaceId,
    itemId: catalogItemId,
  );

  late final filesStore = AppDependencies.stores.keep(
    AttachedFilesStore.new,
    workspaceId: workspaceId,
    itemId: catalogItemId,
  );

  AttachedFilesController? filesController() {
    final workspaceId = this.workspaceId;
    final catalogItemId = this.catalogItemId;

    if (workspaceId == null || catalogItemId == null) {
      return null;
    }

    return AttachedFilesController(
      AppDependencies.get(),
      AppDependencies.get(),
      store: filesStore,
      workspaceId: workspaceId,
      owner: FileOwnerEnum.catalogItem,
      ownerId: catalogItemId,
    );
  }

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceCatalogItemEditionRouteConfig.basePath}'
        '/${workspaceId ?? ''}/catalog-items/${catalogItemId ?? ''}/edit',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceCatalogItemFormPage(
      filesController: filesController(),
      controller: WorkspaceCatalogItemFormController(
        AppDependencies.get(),
        store: store,
        mode: CatalogItemFormModeEnum.edition,
        workspaceId: workspaceId,
        catalogItemId: catalogItemId,
        kind: null,
      ),
    );
  }
}
