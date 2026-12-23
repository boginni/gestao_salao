import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/workspace_invoice_details_controller.dart';
import 'controllers/workspace_invoice_details_store.dart';
import 'pages/workspace_invoice_details_page.dart';

class WorkspaceInvoiceDetailsRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/invoices/:invoiceId';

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
    return WorkspaceInvoiceDetailsRoute(
      workspaceId: params['workspaceId'],
      invoiceId: params['invoiceId'],
    );
  }
}

class WorkspaceInvoiceDetailsRoute extends AppRoute {
  WorkspaceInvoiceDetailsRoute({
    required this.workspaceId,
    required this.invoiceId,
  });

  final String? workspaceId;

  final String? invoiceId;

  late final store = AppDependencies.stores.keep(
    WorkspaceInvoiceDetailsStore.new,
    workspaceId: workspaceId,
    itemId: invoiceId,
  );

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceInvoiceDetailsRouteConfig.basePath}'
        '/${workspaceId ?? ''}/invoices/${invoiceId ?? ''}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceInvoiceDetailsPage(
      controller: WorkspaceInvoiceDetailsController(
        AppDependencies.get(),
        store: store,
        workspaceId: workspaceId,
        invoiceId: invoiceId,
      ),
    );
  }
}
