import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../auth/app_auth_settings.dart';
import '../saved_accounts/controllers/saved_accounts_controller.dart';
import 'controllers/settings_controller.dart';
import 'controllers/settings_store.dart';
import 'pages/settings_page.dart';

class SettingsRouteConfig extends AppRouteConfig {
  static const basePath = 'settings';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return SettingsRoute();
  }
}

class SettingsRoute extends AppRoute {
  SettingsRoute();

  late final store = AppDependencies.stores.keep(SettingsStore.new);

  @override
  String toPath() => '/${SettingsRouteConfig.basePath}';

  /// Also what the dialog and the workspace's navigation show settings with.
  late final authSettings = const AppAuthSettings().view;

  late final controller = SettingsController(
    AppDependencies.get(),
    store: store,
    accountController: AccountSettingsController(
      AppDependencies.get(),
      store: store.account,
    ),
    savedAccountsController: SavedAccountsController(
      AppDependencies.get(),
      store: store.savedAccounts,
      appController: AppDependencies.get(),
    ),
  );

  @override
  Widget toScreen({Object? extra}) {
    return SettingsPage(controller: controller, authSettings: authSettings);
  }
}
