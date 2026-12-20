import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:flutter/material.dart';

import '../../auth/app_account_settings_texts.dart';
import '../../auth/routes/sign_up_route.dart';
import '../../saved_accounts/components/saved_accounts_view.dart';
import '../controllers/settings_controller.dart';

/// The accounts on this device and the signed-in one, following the session
/// while shown.
class AccountSettingsSectionView extends StatefulWidget {
  const AccountSettingsSectionView({
    super.key,
    required this.controller,
    required this.authSettings,
  });

  final SettingsController controller;

  final AuthViewSettings authSettings;

  @override
  State<AccountSettingsSectionView> createState() =>
      _AccountSettingsSectionViewState();
}

class _AccountSettingsSectionViewState
    extends State<AccountSettingsSectionView> {
  SettingsController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        controller.watchAccount();
      },
    );
  }

  @override
  void dispose() {
    controller.stopWatchingAccount();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        SavedAccountsView(
          controller: controller.savedAccountsController,
          showsAddAccount: true,
        ),
        AccountSettingsView(
          controller: controller.accountController,
          authSettings: widget.authSettings,
          texts: getAppAccountSettingsTexts(context),
          onUpgradeGuest: () =>
              context.pushRoute(SignUpRoute(isUpgradingGuest: true)),
        ),
      ],
    );
  }
}
