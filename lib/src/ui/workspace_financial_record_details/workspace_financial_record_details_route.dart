import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import 'controllers/workspace_financial_record_details_controller.dart';
import 'controllers/workspace_financial_record_details_store.dart';
import 'pages/workspace_financial_record_details_page.dart';

class WorkspaceFinancialRecordDetailsRouteConfig extends AppRouteConfig {
  static const basePath = 'workspaces';

  @override
  final fullPath = '/$basePath/:workspaceId/financial-records/:recordId';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    final hasWorkspaceId = params['workspaceId']?.isNotEmpty ?? false;
    final hasRecordId = params['recordId']?.isNotEmpty ?? false;

    return hasWorkspaceId && hasRecordId;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceFinancialRecordDetailsRoute(
      workspaceId: params['workspaceId'],
      recordId: params['recordId'],
    );
  }
}

class WorkspaceFinancialRecordDetailsRoute extends AppRoute {
  WorkspaceFinancialRecordDetailsRoute({
    required this.workspaceId,
    required this.recordId,
  });

  final String? workspaceId;

  final String? recordId;

  late final store = AppDependencies.stores.keep(
    WorkspaceFinancialRecordDetailsStore.new,
    workspaceId: workspaceId,
    itemId: recordId,
  );

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceFinancialRecordDetailsRouteConfig.basePath}'
        '/${workspaceId ?? ''}/financial-records/${recordId ?? ''}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return WorkspaceFinancialRecordDetailsPage(
      controller: WorkspaceFinancialRecordDetailsController(
        AppDependencies.get(),
        store: store,
        workspaceId: workspaceId,
        recordId: recordId,
      ),
    );
  }
}
