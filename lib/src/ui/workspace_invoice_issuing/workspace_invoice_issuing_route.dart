import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/workspace_invoice_issuing_controller.dart';
import 'controllers/workspace_invoice_issuing_store.dart';
import 'pages/workspace_invoice_issuing_page.dart';

class WorkspaceInvoiceIssuingRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/invoices/new';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['workspaceId']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceInvoiceIssuingRoute(workspaceId: params['workspaceId']);
  }
}

class WorkspaceInvoiceIssuingRoute extends AppRoute {
  WorkspaceInvoiceIssuingRoute({
    required this.workspaceId,
  });

  final String? workspaceId;

  late final store = AppDependencies.stores.keep(
    WorkspaceInvoiceIssuingStore.new,
    workspaceId: workspaceId,
  );

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceInvoiceIssuingRouteConfig.basePath}'
        '/${workspaceId ?? ''}/invoices/new',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceInvoiceIssuingPage(
      controller: WorkspaceInvoiceIssuingController(
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
        workspaceId: workspaceId,
      ),
    );
  }
}
