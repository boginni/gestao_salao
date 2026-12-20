import 'package:app_l10n/app_l10n.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';

import '../components/settings_sections_view.dart';
import '../controllers/settings_controller.dart';

/// Opened by its address; the app shows settings in the workspace's
/// navigation or in a dialog.
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.controller,
    required this.authSettings,
  });

  final SettingsController controller;
  final AuthViewSettings authSettings;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  SettingsController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settings),
      ),
      body: SettingsSectionsView(
        controller: controller,
        authSettings: widget.authSettings,
      ),
    );
  }
}
