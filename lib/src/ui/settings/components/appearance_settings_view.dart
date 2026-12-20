import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';

import '../controllers/settings_controller.dart';
import 'appearance_settings_component.dart';
import 'settings_failure_component.dart';

/// Theme and language, following the saved settings.
class AppearanceSettingsView extends StatelessWidget {
  const AppearanceSettingsView({
    super.key,
    required this.controller,
  });

  final SettingsController controller;

  Settings get settings => controller.settings;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: settings.changes,
      builder: (context, snapshot) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            if (settings.failure != null) const SettingsFailureComponent(),
            AppearanceSettingsComponent(
              themeMode: settings.get(AppearanceSettings.themeMode),
              language: settings.get(AppearanceSettings.language),
              onThemeModeChanged: controller.setThemeMode,
              onLanguageChanged: controller.setLanguage,
            ),
          ],
        );
      },
    );
  }
}
