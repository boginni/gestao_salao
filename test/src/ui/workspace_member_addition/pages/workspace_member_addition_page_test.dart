import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/member_addition_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/member_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao/src/domain/dto/params/add_member_params.dart';
import 'package:gestao_salao/src/domain/failures/member_already_exists_failure.dart';
import 'package:gestao_salao/src/domain/repositories/member_repository.dart';
import 'package:gestao_salao/src/ui/workspace_member_addition/controllers/workspace_member_addition_controller.dart';
import 'package:gestao_salao/src/ui/workspace_member_addition/controllers/workspace_member_addition_store.dart';
import 'package:gestao_salao/src/ui/workspace_member_addition/pages/workspace_member_addition_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../material_app_testing.dart';

class MockMemberRepository extends Mock implements MemberRepository {}

void main() {
  const addedAdmin = MemberEntity(
    userId: 'new-id',
    email: 'new@example.com',
    role: MemberRoleEnum.admin,
  );

  late MockMemberRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const AddMemberParams(email: '', role: MemberRoleEnum.worker),
    );
  });

  setUp(() {
    repository = MockMemberRepository();
  });

  Future<void> pumpAdditionPage(
    WidgetTester tester, {
    String? workspaceId = 'workspace-id',
  }) async {
    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) {
          return WorkspaceMemberAdditionPage(
            controller: WorkspaceMemberAdditionController(
              repository,
              store: WorkspaceMemberAdditionStore(),
              workspaceId: workspaceId,
            ),
          );
        },
      ),
    );
    await tester.pump();
  }

  Future<void> addAdmin(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'new@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name (optional)'),
      ' Ana Souza ',
    );
    await tester.tap(find.text('Administrator'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Add member'));
    await tester.pumpAndSettle();
  }

  testWidgets('given an email with no account '
      'when an admin is added '
      'then the page says an account was created and emailed', (tester) async {
    when(() => repository.add('workspace-id', any())).thenAnswer(
      (_) async => const Result.success(
        MemberAdditionEntity(member: addedAdmin, hasCreatedAccount: true),
      ),
    );

    await pumpAdditionPage(tester);
    await addAdmin(tester);

    verify(
      () => repository.add(
        'workspace-id',
        const AddMemberParams(
          email: 'new@example.com',
          name: ' Ana Souza ',
          role: MemberRoleEnum.admin,
        ),
      ),
    ).called(1);
    expect(
      find.text(
        'new@example.com had no account, so we created one and emailed them '
        'a link to set their password.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('given the email is already a member '
      'when it is added '
      'then the form says so', (tester) async {
    when(
      () => repository.add('workspace-id', any()),
    ).thenAnswer(
      (_) async => const Result.failure(MemberAlreadyExistsFailure()),
    );

    await pumpAdditionPage(tester);
    await addAdmin(tester);

    expect(
      find.text('new@example.com is already a member of this workspace.'),
      findsOneWidget,
    );
  });

  testWidgets('given no workspace id '
      'when the page opens '
      'then it says the address is not valid', (tester) async {
    await pumpAdditionPage(tester, workspaceId: null);

    expect(find.text('This page address is not valid'), findsOneWidget);
  });
}
