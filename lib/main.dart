import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';

import 'src/domain/environment_settings.dart';
import 'src/ui/app/app_dependencies.dart';
import 'src/ui/app/app_routes.dart';
import 'src/ui/app/app_widget.dart';
import 'src/ui/app/controllers/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await startApp();
}

/// Runs again after switching accounts, so nothing built for the previous
/// account is kept.
Future<void> startApp() async {
  await AppDependencies.restart();
  await AppDependencies.init();

  final environment = AppDependencies.get<EnvironmentSettings>();
  final settings = AppDependencies.get<Settings>();
  final authSession = AppDependencies.get<AuthAdapter>().session;
  final accounts = AppDependencies.get<AuthAccountsRepository>();
  final accountsResult = await accounts.load();

  if (accountsResult.isFailure) {
    accountsResult.failure.throwError();
  }

  final loadResult = await settings.load();

  settings.failures.listen((failure) => failure.throwError());

  final controller = AppController(
    settings,
    authSession,
    accounts,
    appRoutes: AppRoutes(
      authSession,
      initialPath: environment.initialPath,
    ),
    activeAccountId: accountsResult.success.activeAccountId,
    restartApp: startApp,
  );

  AppDependencies.registerSingleton(controller);

  runApp(
    AppWidget(key: UniqueKey(), controller: controller),
  );

  if (loadResult.isFailure) {
    loadResult.failure.throwError();
  }
}
