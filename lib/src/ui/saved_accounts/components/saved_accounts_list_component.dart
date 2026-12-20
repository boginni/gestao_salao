import 'package:app_l10n/app_l10n.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import 'saved_account_tile.dart';

class SavedAccountsListComponent extends StatelessWidget {
  const SavedAccountsListComponent({
    super.key,
    required this.accounts,
    required this.isSwitching,
    required this.showsAddAccount,
    required this.onSwitch,
    required this.onAddAccount,
    this.padding = EdgeInsets.zero,
  });

  final AuthAccountsEntity accounts;

  final bool isSwitching;

  final bool showsAddAccount;

  final ValueChanged<AuthAccountEntity> onSwitch;

  final VoidCallback onAddAccount;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final signedInAccounts = accounts.accounts
        .where((account) => account.hasUser)
        .toList();
    final hasAccountToSwitchTo = signedInAccounts.any(
      (account) => account.id != accounts.activeAccountId,
    );
    final hasNothingToShow = !hasAccountToSwitchTo && !showsAddAccount;

    if (hasNothingToShow) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: padding,
      child: SettingsGroupComponent(
        title: l10n.accounts_on_this_device,
        children: [
          for (final account in signedInAccounts)
            SavedAccountTile(
              account: account,
              isActive: account.id == accounts.activeAccountId,
              onSwitch: isSwitching ? null : onSwitch,
            ),

          if (showsAddAccount)
            ActionSettingTile(
              title: l10n.add_account,
              icon: Icons.person_add_outlined,
              onTap: isSwitching ? null : onAddAccount,
            ),
        ],
      ),
    );
  }
}
