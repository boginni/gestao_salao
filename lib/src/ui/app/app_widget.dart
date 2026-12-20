import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';

import 'controllers/app_controller.dart';
import 'extensions/appearance_settings_extensions.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({
    super.key,
    required this.controller,
    this.themeSettings = const AppThemeSettings(),
  });

  final AppController controller;

  final AppThemeSettings themeSettings;

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  late final AppLifecycleListener lifecycle;

  late final StreamSubscription<AuthUserEntity?> userSubscription;

  late final ThemeData lightTheme = widget.themeSettings.light();

  late final ThemeData darkTheme = widget.themeSettings.dark();

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onHide: widget.controller.saveSettings,
      onExitRequested: onExitRequested,
    );
    userSubscription = widget.controller.authSession.watchUser().listen(
      (user) {
        widget.controller.checkRouteAccess();
        unawaited(widget.controller.updateActiveAccount(user));
      },
    );
  }

  Future<AppExitResponse> onExitRequested() async {
    await widget.controller.saveSettings();

    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    lifecycle.dispose();
    unawaited(userSubscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;

    return StreamBuilder(
      stream: settings.changes,
      builder: (context, snapshot) {
        return MaterialApp.router(
          title: 'Gestão Salão',
          locale: settings.locale,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: settings.themeMode,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: widget.controller.appRoutes.routes,
          builder: (context, child) {
            return ThemeRegistryWidget(
              lightTheme: lightTheme,
              darkTheme: darkTheme,
              child: child ?? const Offstage(),
            );
          },
        );
      },
    );
  }
}
