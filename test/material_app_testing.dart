import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class MaterialAppTesting extends StatelessWidget {
  const MaterialAppTesting({
    super.key,
    required this.builder,
    this.themeSettings = const AppThemeSettings(usesCustomFont: false),
  });

  final WidgetBuilder builder;

  final AppThemeSettings themeSettings;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      theme: themeSettings.light(),
      darkTheme: themeSettings.dark(),
      home: Builder(builder: builder),
    );
  }
}
