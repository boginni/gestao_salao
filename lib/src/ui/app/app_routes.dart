import 'dart:async';

import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../auth/routes/auth_action_route.dart';
import '../auth/routes/email_verification_route.dart';
import '../auth/routes/one_time_code_route.dart';
import '../auth/routes/password_recovery_route.dart';
import '../auth/routes/password_reset_route.dart';
import '../auth/routes/sign_in_route.dart';
import '../auth/routes/sign_up_route.dart';
import '../settings/settings_route.dart';
import '../splash/splash_route.dart';
import '../workspace_creation/workspace_creation_route.dart';
import '../workspace_edition/workspace_edition_route.dart';
import '../workspace_legal_entity_form/workspace_legal_entity_form_route.dart';
import '../workspace_member_addition/workspace_member_addition_route.dart';
import '../workspace_shell/workspace_shell_route.dart';
import '../workspace_shell/workspace_unknown_module_route.dart';
import '../workspaces/workspaces_route.dart';

class AppRoutes {
  AppRoutes(
    this.authSession, {
    this.initialPath = '',
  });

  final AuthSessionRepository authSession;

  final String initialPath;

  GoRouter? _router;

  final navigatorKey = GlobalKey<NavigatorState>();

  GoRouter get routes {
    return _router ??= GoRouter(
      initialLocation: initialPath.isEmpty
          ? SplashRoute().toPath()
          : initialPath,
      navigatorKey: navigatorKey,
      routes: [
        CustomGoRoute(
          config: SplashRouteConfig(),
        ),
        CustomGoRoute(
          config: WorkspacesRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceCreationRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceMemberAdditionRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceEditionRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceLegalEntityCreationRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceLegalEntityEditionRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        WorkspaceShellRoutes(redirect: redirectSignedOutToSignIn).route,
        CustomGoRoute(
          config: WorkspaceUnknownModuleRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: SettingsRouteConfig(),
        ),
        CustomGoRoute(
          config: SignInRouteConfig(),
        ),
        CustomGoRoute(
          config: SignUpRouteConfig(),
        ),
        CustomGoRoute(
          config: PasswordRecoveryRouteConfig(),
        ),
        CustomGoRoute(
          config: PasswordResetRouteConfig(),
        ),
        CustomGoRoute(
          config: OneTimeCodeRouteConfig(),
        ),
        CustomGoRoute(
          config: EmailVerificationRouteConfig(),
        ),
        CustomGoRoute(
          config: AuthActionRouteConfig(),
        ),
      ],
    );
  }

  /// Only decides where to go: the server checks the token on every request.
  Future<String?> redirectSignedOutToSignIn(
    BuildContext context,
    GoRouterState state,
  ) async {
    final userResult = await authSession.currentUser();

    if (userResult.isFailure) {
      unawaited(Future.microtask(userResult.failure.throwError));

      return SignInRoute().toPath();
    }

    final user = userResult.success;

    if (user == null) {
      return SignInRoute().toPath();
    }

    if (user.hasUnverifiedEmail) {
      return EmailVerificationRoute().toPath();
    }

    return null;
  }
}
