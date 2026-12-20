import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings/feature_settings.dart';

import '../app_routes.dart';

class AppController {
  final Settings settings;
  final AuthSessionRepository authSession;
  final AuthAccountsRepository accounts;
  final AppRoutes appRoutes;

  /// The saved account the auth was created for.
  final String activeAccountId;

  /// Creates the app's dependencies again, for the account now active.
  final Future<void> Function() restartApp;

  const AppController(
    this.settings,
    this.authSession,
    this.accounts, {
    required this.appRoutes,
    required this.activeAccountId,
    required this.restartApp,
  });

  Future<void> init() async {}

  Future<void> saveSettings() => settings.flush();

  void checkRouteAccess() => appRoutes.routes.refresh();

  /// Signing in saves who it is; signing out of a saved account removes it
  /// and opens the next one.
  Future<void> updateActiveAccount(AuthUserEntity? user) async {
    if (user != null) {
      final rememberResult = await accounts.remember(activeAccountId, user);

      if (rememberResult.isFailure) {
        rememberResult.failure.throwError();
      }

      return;
    }

    final loadResult = await accounts.load();

    if (loadResult.isFailure) {
      loadResult.failure.throwError();
    }

    final activeAccount = loadResult.success.activeAccount;
    final hasSignedOutOfSavedAccount =
        activeAccount.id == activeAccountId && activeAccount.hasUser;

    if (hasSignedOutOfSavedAccount == false) {
      return;
    }

    final removeResult = await accounts.remove(activeAccountId);

    if (removeResult.isFailure) {
      removeResult.failure.throwError();
    }

    await _restartForActiveAccount();
  }

  Future<void> switchAccount(String accountId) async {
    final switchResult = await accounts.switchTo(accountId);

    if (switchResult.isFailure) {
      switchResult.failure.throwError();
    }

    await _restartForActiveAccount();
  }

  /// Keeps the current account and opens sign-in for another.
  Future<void> addAccount() async {
    final addResult = await accounts.addAccount();

    if (addResult.isFailure) {
      addResult.failure.throwError();
    }

    await _restartForActiveAccount();
  }

  Future<void> _restartForActiveAccount() async {
    await saveSettings();
    await restartApp();
  }
}
