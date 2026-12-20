import 'package:app_l10n/app_l10n.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

class SavedAccountTile extends StatelessWidget {
  const SavedAccountTile({
    super.key,
    required this.account,
    required this.isActive,
    required this.onSwitch,
  });

  final AuthAccountEntity account;

  final bool isActive;

  /// Null while switching.
  final ValueChanged<AuthAccountEntity>? onSwitch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onSwitch = this.onSwitch;
    final canSwitch = !isActive && onSwitch != null;

    return ActionSettingTile(
      title: account.email,
      subtitle: isActive ? l10n.in_use : l10n.switch_to_this_account,
      icon: Icons.account_circle_outlined,
      trailingIcon: isActive ? Icons.check : Icons.swap_horiz,
      onTap: canSwitch ? () => onSwitch(account) : null,
    );
  }
}
