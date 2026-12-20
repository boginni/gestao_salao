import 'package:app_l10n/app_l10n.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../controllers/settings_controller.dart';
import 'account_settings_section_view.dart';
import 'appearance_settings_view.dart';

/// Every section: side by side when wide, a list when not.
class SettingsSectionsView extends StatelessWidget {
  const SettingsSectionsView({
    super.key,
    required this.controller,
    required this.authSettings,
  });

  final SettingsController controller;

  final AuthViewSettings authSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: controller.store,
      builder: (context, child) {
        return SettingsAdaptiveView(
          selectedId: controller.store.selectedSection,
          onSelect: controller.selectSection,
          sections: [
            SettingsSectionEntity(
              id: 'appearance',
              title: l10n.appearance,
              icon: Icons.palette_outlined,
              children: [AppearanceSettingsView(controller: controller)],
            ),
            SettingsSectionEntity(
              id: 'account',
              title: l10n.account,
              icon: Icons.person_outline,
              children: [
                AccountSettingsSectionView(
                  controller: controller,
                  authSettings: authSettings,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
