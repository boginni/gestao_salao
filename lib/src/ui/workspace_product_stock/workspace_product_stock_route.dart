import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/workspace_product_stock_controller.dart';
import 'controllers/workspace_product_stock_store.dart';
import 'pages/workspace_product_stock_page.dart';

class WorkspaceProductStockRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/catalog-items/:catalogItemId/stock';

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
    return WorkspaceProductStockRoute(
      workspaceId: params['workspaceId'],
      catalogItemId: params['catalogItemId'],
    );
  }
}

/// A product's stock: what is in it, its movements, and recording one.
class WorkspaceProductStockRoute extends AppRoute {
  WorkspaceProductStockRoute({
    required this.workspaceId,
    required this.catalogItemId,
  });

  final String? workspaceId;

  final String? catalogItemId;

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceProductStockRouteConfig.basePath}'
        '/${workspaceId ?? ''}/catalog-items/${catalogItemId ?? ''}/stock',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceProductStockPage(
      controller: WorkspaceProductStockController(
        AppDependencies.get(),
        store: AppDependencies.stores.keep(
          WorkspaceProductStockStore.new,
          workspaceId: workspaceId,
          itemId: catalogItemId,
        ),
        workspaceId: workspaceId,
        catalogItemId: catalogItemId,
      ),
    );
  }
}
