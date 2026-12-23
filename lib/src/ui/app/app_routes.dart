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
import '../workspace_catalog_item_form/workspace_catalog_item_form_route.dart';
import '../workspace_client_form/workspace_client_form_route.dart';
import '../workspace_invoice_danfse/workspace_invoice_danfse_route.dart';
import '../workspace_financial_record_details/workspace_financial_record_details_route.dart';
import '../analytics_prototype/analytics_prototype_route.dart';
import '../animations_prototype/animations_prototype_route.dart';
import '../pricing_prototype/pricing_prototype_route.dart';
import '../site_prototype/site_prototype_route.dart';
import '../prototypes/prototypes_route.dart';
import '../workspace_session/workspace_session_route.dart';
import '../workspace_invoice_details/workspace_invoice_details_route.dart';
import '../workspace_invoice_issuing/workspace_invoice_issuing_route.dart';
import '../workspace_legal_entity_form/workspace_legal_entity_form_route.dart';
import '../workspace_member_addition/workspace_member_addition_route.dart';
import '../workspace_product_stock/workspace_product_stock_route.dart';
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
        CustomGoRoute(
          config: WorkspaceClientCreationRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceClientEditionRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceCatalogItemCreationRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceCatalogItemEditionRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceProductStockRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceInvoiceIssuingRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: PrototypesRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: PricingPrototypeRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: AnimationsPrototypeRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: SitePrototypeRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: AnalyticsPrototypeRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceSessionRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceFinancialRecordDetailsRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceInvoiceDetailsRouteConfig(),
          redirect: redirectSignedOutToSignIn,
        ),
        CustomGoRoute(
          config: WorkspaceInvoiceDanfseRouteConfig(),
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
