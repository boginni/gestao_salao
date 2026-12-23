import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/member_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao/src/domain/repositories/client_repository.dart';
import 'package:gestao_salao/src/domain/repositories/legal_entity_repository.dart';
import 'package:gestao_salao/src/domain/repositories/member_repository.dart';
import 'package:gestao_salao/src/domain/repositories/workspace_repository.dart';
import 'package:gestao_salao/src/ui/app/app_dependencies.dart';
import 'package:gestao_salao/src/ui/app/app_routes.dart';
import 'package:gestao_salao/src/ui/workspace_shell/pages/workspace_shell_page.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthSessionRepository extends Mock implements AuthSessionRepository {}

class MockWorkspaceRepository extends Mock implements WorkspaceRepository {}

class MockMemberRepository extends Mock implements MemberRepository {}

class MockLegalEntityRepository extends Mock implements LegalEntityRepository {}

class MockClientRepository extends Mock implements ClientRepository {}

void main() {
  const workspace = WorkspaceEntity(
    id: 'workspace-id',
    name: 'Downtown',
    address: 'Main St 1',
  );

  late MockWorkspaceRepository workspaces;
  late MockMemberRepository members;
  late MockLegalEntityRepository legalEntities;
  late MockClientRepository clients;

  setUp(() async {
    await AppDependencies.restart();

    workspaces = MockWorkspaceRepository();
    members = MockMemberRepository();
    legalEntities = MockLegalEntityRepository();
    clients = MockClientRepository();

    when(
      () => workspaces.findMineById('workspace-id'),
    ).thenAnswer((_) async => const Result.success(workspace));
    when(() => members.findByWorkspace('workspace-id')).thenAnswer(
      (_) async => const Result.success([
        MemberEntity(
          userId: 'owner-id',
          email: 'owner@example.com',
          role: MemberRoleEnum.owner,
        ),
      ]),
    );

    AppDependencies.registerSingleton<WorkspaceRepository>(workspaces);
    when(
      () => legalEntities.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => const Result.success([]));

    AppDependencies.registerSingleton<MemberRepository>(members);
    when(
      () => clients.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => const Result.success([]));
    AppDependencies.registerSingleton<LegalEntityRepository>(legalEntities);
    AppDependencies.registerSingleton<ClientRepository>(clients);
  });

  tearDown(AppDependencies.restart);

  Future<GoRouter> openWorkspace(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final authSession = MockAuthSessionRepository();

    when(authSession.currentUser).thenAnswer(
      (_) async => const Result.success(
        AuthUserEntity(
          id: 'owner-id',
          email: 'owner@example.com',
          isEmailVerified: true,
        ),
      ),
    );

    final router = AppRoutes(
      authSession,
      initialPath: '/workspaces/workspace-id/dashboard',
    ).routes;
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: const AppThemeSettings(usesCustomFont: false).light(),
      ),
    );
    await tester.pumpAndSettle();

    return router;
  }

  testWidgets('given a workspace open on its dashboard '
      'when Admin is chosen in the navigation '
      'then the admin module shows inside the same frame', (tester) async {
    await openWorkspace(tester);

    final frame = tester.state(find.byType(WorkspaceShellPage));

    expect(find.text('owner@example.com'), findsNothing);

    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Members'), findsOneWidget);
    expect(find.text('owner@example.com'), findsOneWidget);
    expect(tester.state(find.byType(WorkspaceShellPage)), same(frame));
    verify(() => workspaces.findMineById('workspace-id')).called(2);
  });

  testWidgets('given the admin module was opened '
      'when another module is chosen and then Admin again '
      'then it is shown as left, without loading it again', (tester) async {
    await openWorkspace(tester);
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clients'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    expect(find.text('owner@example.com'), findsOneWidget);
    verify(() => members.findByWorkspace('workspace-id')).called(1);
  });

  testWidgets('given the admin module was opened '
      'when a page outside the workspace is opened and closed '
      'then the members are still on screen while they load again', (
    tester,
  ) async {
    final router = await openWorkspace(tester);

    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    router.go('/workspaces/workspace-id/members/new');
    await tester.pumpAndSettle();
    router.go('/workspaces/workspace-id/admin');

    final shell = find.byType(WorkspaceShellPage);

    for (var frame = 0; frame < 10 && shell.evaluate().isEmpty; frame++) {
      await tester.pump();
    }

    expect(shell, findsOneWidget);

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('owner@example.com'), findsOneWidget);
  });
}
