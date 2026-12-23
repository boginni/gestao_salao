import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/workspace_invoice_danfse_controller.dart';
import 'controllers/workspace_invoice_danfse_store.dart';
import 'pages/workspace_invoice_danfse_page.dart';

class WorkspaceInvoiceDanfseRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/invoices/:invoiceId/danfse';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    final hasWorkspaceId = params['workspaceId']?.isNotEmpty ?? false;
    final hasInvoiceId = params['invoiceId']?.isNotEmpty ?? false;

    return hasWorkspaceId && hasInvoiceId;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceInvoiceDanfseRoute(
      workspaceId: params['workspaceId'],
      invoiceId: params['invoiceId'],
    );
  }
}

class WorkspaceInvoiceDanfseRoute extends AppRoute {
  WorkspaceInvoiceDanfseRoute({
    required this.workspaceId,
    required this.invoiceId,
  });

  final String? workspaceId;

  final String? invoiceId;

  late final store = AppDependencies.stores.keep(
    WorkspaceInvoiceDanfseStore.new,
    workspaceId: workspaceId,
    itemId: invoiceId,
  );

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceInvoiceDanfseRouteConfig.basePath}'
        '/${workspaceId ?? ''}/invoices/${invoiceId ?? ''}/danfse',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceInvoiceDanfsePage(
      controller: WorkspaceInvoiceDanfseController(
        AppDependencies.get(),
        store: store,
        workspaceId: workspaceId,
        invoiceId: invoiceId,
      ),
    );
  }
}
