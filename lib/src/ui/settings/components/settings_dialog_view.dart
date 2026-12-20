import 'package:app_l10n/app_l10n.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../controllers/settings_controller.dart';
import 'settings_sections_view.dart';

/// The settings outside a workspace, over the page that opened them.
class SettingsDialogView extends StatelessWidget {
  const SettingsDialogView({
    super.key,
    required this.controller,
    required this.authSettings,
  });

  final SettingsController controller;

  final AuthViewSettings authSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SettingsDialog(
      title: l10n.settings,
      closeLabel: l10n.close,
      onClose: () => Navigator.of(context).pop(),
      child: SettingsSectionsView(
        controller: controller,
        authSettings: authSettings,
      ),
    );
  }
}
