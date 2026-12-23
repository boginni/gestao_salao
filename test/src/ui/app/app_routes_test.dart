import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/ui/app/app_routes.dart';
import 'package:gestao_salao/src/ui/workspace_shell/entities/workspace_module_enum.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthSessionRepository extends Mock implements AuthSessionRepository {}

void main() {
  test(
    'given every module '
    'when the router is built '
    'then each has a path of its own, and unknown names come after them',
    () {
      final router = AppRoutes(MockAuthSessionRepository()).routes;
      List<String> pathsIn(List<RouteBase> routes) {
        return [
          for (final route in routes) ...[
            if (route is GoRoute) route.path,
            if (route is StatefulShellRoute)
              for (final branch in route.branches) ...pathsIn(branch.routes),
          ],
        ];
      }

      final paths = pathsIn(router.configuration.routes);

      for (final module in WorkspaceModuleEnum.values) {
        expect(paths, contains('/workspaces/:workspaceId/${module.name}'));
      }

      final modulePathIndex = paths.indexOf('/workspaces/:workspaceId/admin');
      final unknownModulePathIndex = paths.indexOf(
        '/workspaces/:workspaceId/:moduleName',
      );

      expect(unknownModulePathIndex, greaterThan(modulePathIndex));
    },
  );

  test('given the invoices module and an invoice of it '
      'when their addresses are matched '
      'then each opens its own route', () {
    final router = AppRoutes(MockAuthSessionRepository()).routes;

    final moduleMatch = router.configuration.findMatch(
      Uri.parse('/workspaces/workspace-id/invoices'),
    );
    final invoiceMatch = router.configuration.findMatch(
      Uri.parse('/workspaces/workspace-id/invoices/invoice-id'),
    );

    expect(moduleMatch.fullPath, '/workspaces/:workspaceId/invoices');
    expect(
      invoiceMatch.fullPath,
      '/workspaces/:workspaceId/invoices/:invoiceId',
    );
  });

  test('given the money in and out module and a record of it '
      'when their addresses are matched '
      'then each opens its own route', () {
    final router = AppRoutes(MockAuthSessionRepository()).routes;

    final moduleMatch = router.configuration.findMatch(
      Uri.parse('/workspaces/workspace-id/financialRecords'),
    );
    final recordMatch = router.configuration.findMatch(
      Uri.parse('/workspaces/workspace-id/financial-records/record-id'),
    );

    expect(moduleMatch.fullPath, '/workspaces/:workspaceId/financialRecords');
    expect(
      recordMatch.fullPath,
      '/workspaces/:workspaceId/financial-records/:recordId',
    );
  });
}
