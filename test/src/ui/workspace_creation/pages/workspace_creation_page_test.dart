import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao/src/domain/repositories/workspace_repository.dart';
import 'package:gestao_salao/src/ui/workspace_creation/controllers/workspace_creation_controller.dart';
import 'package:gestao_salao/src/ui/workspace_creation/controllers/workspace_creation_store.dart';
import 'package:gestao_salao/src/ui/workspace_creation/pages/workspace_creation_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../material_app_testing.dart';

class MockWorkspaceRepository extends Mock implements WorkspaceRepository {}

void main() {
  late MockWorkspaceRepository repository;
  late WorkspaceCreationController controller;

  setUpAll(() {
    registerFallbackValue(const CreateWorkspaceParams(name: '', address: ''));
  });

  setUp(() {
    repository = MockWorkspaceRepository();
    controller = WorkspaceCreationController(
      repository,
      store: WorkspaceCreationStore(),
    );
  });

  Future<void> pumpCreationPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialAppTesting(
        builder: (context) {
          return WorkspaceCreationPage(controller: controller);
        },
      ),
    );
  }

  Future<void> fillAndCreate(
    WidgetTester tester, {
    required String name,
    String address = '',
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), name);
    await tester.enterText(find.byType(TextFormField).at(1), address);
    await tester.tap(find.text('Create'));
    await tester.pump();
  }

  testWidgets('given an empty name '
      'when Create is tapped '
      'then the field says so and nothing is sent', (tester) async {
    await pumpCreationPage(tester);

    await fillAndCreate(tester, name: '   ');

    expect(find.text('Name cannot be empty'), findsOneWidget);
    verifyNever(() => repository.create(any()));
  });

  testWidgets('given a name and an address '
      'when Create is tapped '
      'then the repository receives what was typed', (tester) async {
    when(() => repository.create(any())).thenAnswer(
      (_) async => const Result.success(
        WorkspaceEntity(id: 'new', name: 'Downtown', address: ''),
      ),
    );

    await pumpCreationPage(tester);

    await fillAndCreate(
      tester,
      name: 'Downtown',
      address: '100 Main Street',
    );

    verify(
      () => repository.create(
        const CreateWorkspaceParams(
          name: 'Downtown',
          address: '100 Main Street',
        ),
      ),
    ).called(1);
  });

  testWidgets('given the repository fails '
      'when Create is tapped '
      'then the page says so and the failure is reported', (tester) async {
    when(
      () => repository.create(any()),
    ).thenAnswer((_) async => const Result.failure(TestFailure()));

    await pumpCreationPage(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Downtown');

    await expectLater(
      controller.create(onCreated: (workspace) {}),
      throwsA(isA<TestFailure>()),
    );
    await tester.pump();

    expect(
      find.text('Could not create the workspace. Try again.'),
      findsOneWidget,
    );
  });
}
