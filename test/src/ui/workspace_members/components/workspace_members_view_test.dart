import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/member_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao/src/domain/repositories/member_repository.dart';
import 'package:gestao_salao/src/ui/workspace_members/components/workspace_members_view.dart';
import 'package:gestao_salao/src/ui/workspace_members/controllers/workspace_members_controller.dart';
import 'package:gestao_salao/src/ui/workspace_members/controllers/workspace_members_store.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../material_app_testing.dart';

class MockMemberRepository extends Mock implements MemberRepository {}

void main() {
  const owner = MemberEntity(
    userId: 'owner-id',
    email: 'owner@example.com',
    role: MemberRoleEnum.owner,
  );
  const worker = MemberEntity(
    userId: 'worker-id',
    email: 'worker@example.com',
    role: MemberRoleEnum.worker,
  );

  late MockMemberRepository repository;

  setUp(() {
    repository = MockMemberRepository();

    when(
      () => repository.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => const Result.success([owner, worker]));
    when(
      () => repository.remove('workspace-id', memberUserId: 'worker-id'),
    ).thenAnswer((_) async => const Result.success());
  });

  Future<void> pumpMembers(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) {
          return Scaffold(
            body: SingleChildScrollView(
              child: WorkspaceMembersView(
                controller: WorkspaceMembersController(
                  repository,
                  store: WorkspaceMembersStore(),
                  workspaceId: 'workspace-id',
                ),
              ),
            ),
          );
        },
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('given an owner and a worker '
      'when the list is shown '
      'then only the worker has options', (tester) async {
    await pumpMembers(tester);

    expect(find.text('owner@example.com'), findsOneWidget);
    expect(find.byTooltip('Member options'), findsOneWidget);
  });

  testWidgets('given a worker '
      'when Remove is chosen and confirmed '
      'then they are removed and leave the list', (tester) async {
    await pumpMembers(tester);

    await tester.tap(find.byTooltip('Member options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.text('Remove worker@example.com?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    verify(
      () => repository.remove('workspace-id', memberUserId: 'worker-id'),
    ).called(1);
    expect(find.text('worker@example.com'), findsNothing);
  });

  testWidgets('given a worker '
      'when Remove is chosen and cancelled '
      'then nothing is removed', (tester) async {
    await pumpMembers(tester);

    await tester.tap(find.byTooltip('Member options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(
      () => repository.remove(any(), memberUserId: any(named: 'memberUserId')),
    );
    expect(find.text('worker@example.com'), findsOneWidget);
  });
}
