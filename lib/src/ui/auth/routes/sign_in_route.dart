import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';

import '../../app/app_dependencies.dart';
import '../../saved_accounts/components/saved_accounts_view.dart';
import '../../saved_accounts/controllers/saved_accounts_controller.dart';
import '../../saved_accounts/controllers/saved_accounts_store.dart';
import '../app_auth_settings.dart';
import '../components/sign_in_with_saved_accounts_component.dart';

class SignInRouteConfig extends AppRouteConfig {
  static const basePath = 'sign-in';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return SignInRoute();
  }
}

class SignInRoute extends AppRoute {
  SignInRoute();

  late final store = SignInStore();

  late final savedAccountsStore = SavedAccountsStore();

  @override
  String toPath() => Uri(
    path: '/${SignInRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return SignInWithSavedAccountsComponent(
      signIn: SignInView(
        controller: SignInController(
          AppDependencies.get(),
          store: store,
          destinationSettings: const AppAuthSettings().destinationSettings,
        ),
        settings: const AppAuthSettings().view,
      ),
      savedAccounts: SavedAccountsView(
        controller: SavedAccountsController(
          AppDependencies.get(),
          store: savedAccountsStore,
          appController: AppDependencies.get(),
        ),
        showsAddAccount: false,
        padding: const EdgeInsets.all(16),
      ),
    );
  }
}
