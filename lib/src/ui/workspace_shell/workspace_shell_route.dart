import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/app_dependencies.dart';
import '../settings/components/account_settings_section_view.dart';
import '../settings/components/appearance_settings_view.dart';
import '../settings/settings_route.dart';
import '../workspace_details/components/workspace_details_view.dart';
import '../workspace_details/controllers/workspace_details_controller.dart';
import '../workspace_details/controllers/workspace_details_store.dart';
import '../workspace_legal_entities/components/workspace_legal_entities_view.dart';
import '../workspace_legal_entities/controllers/workspace_legal_entities_controller.dart';
import '../workspace_legal_entities/controllers/workspace_legal_entities_store.dart';
import '../workspace_members/components/workspace_members_view.dart';
import '../workspace_members/controllers/workspace_members_controller.dart';
import '../workspace_members/controllers/workspace_members_store.dart';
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
      _ => ModulePlaceholderComponent(module: module),
    };
  }
}
