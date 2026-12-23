import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/app_dependencies.dart';
import '../settings/components/account_settings_section_view.dart';
import '../settings/components/appearance_settings_view.dart';
import '../settings/settings_route.dart';
import '../../domain/dto/entities/catalog_item_kind_enum.dart';
import '../workspace_catalog_items/components/workspace_catalog_items_view.dart';
import '../workspace_catalog_items/controllers/workspace_catalog_items_controller.dart';
import '../workspace_catalog_items/controllers/workspace_catalog_items_store.dart';
import '../workspace_clients/components/workspace_clients_view.dart';
import '../workspace_clients/controllers/workspace_clients_controller.dart';
import '../workspace_clients/controllers/workspace_clients_store.dart';
import '../workspace_details/components/workspace_details_view.dart';
import '../workspace_financial_records/components/workspace_financial_records_view.dart';
import '../workspace_financial_records/controllers/workspace_financial_records_controller.dart';
import '../workspace_financial_records/controllers/workspace_financial_records_store.dart';
import '../workspace_invoices/components/workspace_invoices_view.dart';
import '../workspace_invoices/controllers/workspace_invoices_controller.dart';
import '../workspace_invoices/controllers/workspace_invoices_store.dart';
import '../workspace_details/controllers/workspace_details_controller.dart';
import '../workspace_details/controllers/workspace_details_store.dart';
import '../workspace_legal_entities/components/workspace_legal_entities_view.dart';
import '../workspace_legal_entities/controllers/workspace_legal_entities_controller.dart';
import '../workspace_legal_entities/controllers/workspace_legal_entities_store.dart';
import '../workspace_members/components/workspace_members_view.dart';
import '../workspace_members/controllers/workspace_members_controller.dart';
import '../workspace_members/controllers/workspace_members_store.dart';
import '../workspace_price_tables/components/workspace_price_tables_view.dart';
import '../workspace_price_tables/controllers/workspace_price_tables_controller.dart';
import '../workspace_price_tables/controllers/workspace_price_tables_store.dart';
import '../workspace_stock_movements/components/workspace_stock_movements_view.dart';
import '../workspace_stock_movements/controllers/workspace_stock_movements_controller.dart';
import '../workspace_stock_movements/controllers/workspace_stock_movements_store.dart';
import 'components/module_placeholder_component.dart';
import 'components/workspace_admin_component.dart';
import 'components/workspace_module_scroll_component.dart';
import 'controllers/workspace_shell_controller.dart';
import 'controllers/workspace_shell_store.dart';
import 'entities/workspace_module_enum.dart';
import 'pages/workspace_shell_page.dart';

/// The workspace's frame (bar and navigation), built once while its modules
/// change inside it. go_router's `StatefulShellRoute`, which
/// `custom_go_router` doesn't offer yet: one branch per module, each keeping
/// its page while another is shown.
class WorkspaceShellRoutes {
  const WorkspaceShellRoutes({
    required this.redirect,
    this.unknownWorkspaceId = '-',
  });

  final GoRouterRedirect redirect;

  /// go_router requires a branch's first address to have no parameters. It
  /// only opens it for `goBranch`, which the app never calls: it always goes
  /// to a module with the real workspace id.
  final String unknownWorkspaceId;

  StatefulShellRoute get route {
    return StatefulShellRoute.indexedStack(
      redirect: redirect,
      builder: (context, state, navigationShell) {
        final workspaceId = state.pathParameters['workspaceId'];

        return WorkspaceShellPage(
          key: ValueKey(workspaceId),
          controller: WorkspaceShellController(
            AppDependencies.get(),
            store: AppDependencies.stores.keep(
              WorkspaceShellStore.new,
              workspaceId: workspaceId,
            ),
            workspaceId: workspaceId,
          ),
          module: WorkspaceModuleEnum.values[navigationShell.currentIndex],
          moduleContent: navigationShell,
        );
      },
      branches: [
        for (final module in WorkspaceModuleEnum.values)
          StatefulShellBranch(
            initialLocation: WorkspaceShellRoute(
              workspaceId: unknownWorkspaceId,
              module: module,
            ).toPath(),
            routes: [
              CustomGoRoute(config: WorkspaceShellRouteConfig(module: module)),
            ],
          ),
      ],
    );
  }
}

class WorkspaceShellRouteConfig extends AppRouteConfig {
  WorkspaceShellRouteConfig({required this.module});

  static const basePath = 'workspaces';

  final WorkspaceModuleEnum module;

  @override
  late final fullPath = '/$basePath/:workspaceId/${module.name}';

  @override
  bool get isPublicRoute => false;

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return params['workspaceId']?.isNotEmpty ?? false;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return WorkspaceShellRoute(
      workspaceId: params['workspaceId'],
      module: module,
    );
  }
}

/// A module of a workspace; its screen is the module's content, inside the
/// frame `WorkspaceShellRoutes` builds.
class WorkspaceShellRoute extends AppRoute {
  WorkspaceShellRoute({
    required this.workspaceId,
    required this.module,
  });

  final String? workspaceId;

  final WorkspaceModuleEnum module;

  late final settingsRoute = SettingsRoute();

  @override
  String toPath() => Uri(
    path:
        '/${WorkspaceShellRouteConfig.basePath}/${workspaceId ?? ''}/${module.name}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return switch (module) {
      WorkspaceModuleEnum.admin => WorkspaceAdminComponent(
        workspaceSection: WorkspaceDetailsView(
          controller: WorkspaceDetailsController(
            AppDependencies.get(),
            store: AppDependencies.stores.keep(
              WorkspaceDetailsStore.new,
              workspaceId: workspaceId,
            ),
            workspaceId: workspaceId ?? '',
          ),
        ),
        fiscalDataSection: WorkspaceLegalEntitiesView(
          controller: WorkspaceLegalEntitiesController(
            AppDependencies.get(),
            store: AppDependencies.stores.keep(
              WorkspaceLegalEntitiesStore.new,
              workspaceId: workspaceId,
            ),
            workspaceId: workspaceId ?? '',
          ),
        ),
        membersSection: WorkspaceMembersView(
          controller: WorkspaceMembersController(
            AppDependencies.get(),
            store: AppDependencies.stores.keep(
              WorkspaceMembersStore.new,
              workspaceId: workspaceId,
            ),
            workspaceId: workspaceId ?? '',
          ),
        ),
      ),
      WorkspaceModuleEnum.account => WorkspaceModuleScrollComponent(
        child: AccountSettingsSectionView(
          controller: settingsRoute.controller,
          authSettings: settingsRoute.authSettings,
        ),
      ),
      WorkspaceModuleEnum.settings => WorkspaceModuleScrollComponent(
        child: AppearanceSettingsView(controller: settingsRoute.controller),
      ),
      WorkspaceModuleEnum.clients => WorkspaceClientsView(
        controller: WorkspaceClientsController(
          AppDependencies.get(),
          store: AppDependencies.stores.keep(
            WorkspaceClientsStore.new,
            workspaceId: workspaceId,
          ),
          workspaceId: workspaceId ?? '',
        ),
      ),
      WorkspaceModuleEnum.services => WorkspaceCatalogItemsView(
        controller: WorkspaceCatalogItemsController(
          AppDependencies.get(),
          store: AppDependencies.stores.keep(
            WorkspaceCatalogItemsStore.new,
            workspaceId: workspaceId,
            itemId: CatalogItemKindEnum.service.name,
          ),
          workspaceId: workspaceId ?? '',
          kind: CatalogItemKindEnum.service,
        ),
      ),
      WorkspaceModuleEnum.products => WorkspaceCatalogItemsView(
        controller: WorkspaceCatalogItemsController(
          AppDependencies.get(),
          store: AppDependencies.stores.keep(
            WorkspaceCatalogItemsStore.new,
            workspaceId: workspaceId,
            itemId: CatalogItemKindEnum.product.name,
          ),
          workspaceId: workspaceId ?? '',
          kind: CatalogItemKindEnum.product,
        ),
      ),
      WorkspaceModuleEnum.priceTables => WorkspacePriceTablesView(
        controller: WorkspacePriceTablesController(
          AppDependencies.get(),
          store: AppDependencies.stores.keep(
            WorkspacePriceTablesStore.new,
            workspaceId: workspaceId,
          ),
          workspaceId: workspaceId ?? '',
        ),
      ),
      WorkspaceModuleEnum.financialRecords => WorkspaceFinancialRecordsView(
        controller: WorkspaceFinancialRecordsController(
          AppDependencies.get(),
          store: AppDependencies.stores.keep(
            WorkspaceFinancialRecordsStore.new,
            workspaceId: workspaceId,
          ),
          workspaceId: workspaceId ?? '',
        ),
      ),
      WorkspaceModuleEnum.stockMovements => WorkspaceStockMovementsView(
        controller: WorkspaceStockMovementsController(
          AppDependencies.get(),
          store: AppDependencies.stores.keep(
            WorkspaceStockMovementsStore.new,
            workspaceId: workspaceId,
          ),
          workspaceId: workspaceId ?? '',
        ),
      ),
      WorkspaceModuleEnum.invoices => WorkspaceInvoicesView(
        controller: WorkspaceInvoicesController(
          AppDependencies.get(),
          store: AppDependencies.stores.keep(
            WorkspaceInvoicesStore.new,
            workspaceId: workspaceId,
          ),
          workspaceId: workspaceId ?? '',
        ),
      ),
      _ => ModulePlaceholderComponent(module: module),
    };
  }
}
