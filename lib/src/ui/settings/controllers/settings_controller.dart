import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:feature_settings/feature_settings.dart';

import '../../saved_accounts/controllers/saved_accounts_controller.dart';
import 'settings_store.dart';

class SettingsController {
  final Settings settings;
  final SettingsStore store;
  final AccountSettingsController accountController;
  final SavedAccountsController savedAccountsController;

  const SettingsController(
    this.settings, {
    required this.store,
    required this.accountController,
    required this.savedAccountsController,
  });

  /// The account section follows the session while it is shown.
  void watchAccount() {
    accountController.init();
  }

  void stopWatchingAccount() {
    store.account.userSubscription = null;
  }

  void selectSection(String section) {
    store.selectedSection = section;
  }

  void setThemeMode(ThemeModeEnum themeMode) =>
      settings.set(AppearanceSettings.themeMode, themeMode);

  void setLanguage(String? language) =>
      settings.set(AppearanceSettings.language, language);
}
