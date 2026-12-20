import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao/src/domain/repositories/workspace_repository.dart';
import 'package:gestao_salao/src/ui/workspace_details/controllers/workspace_details_controller.dart';
import 'package:gestao_salao/src/ui/workspace_details/controllers/workspace_details_store.dart';
import 'package:mocktail/mocktail.dart';

class MockWorkspaceRepository extends Mock implements WorkspaceRepository {}

void main() {
  late MockWorkspaceRepository repository;
  late WorkspaceDetailsStore store;
  late WorkspaceDetailsController controller;

  setUp(() {
    repository = MockWorkspaceRepository();
    store = WorkspaceDetailsStore();
    controller = WorkspaceDetailsController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
    );
  });

  test('given the workspace exists '
      'when init runs '
      'then the store has it', () async {
    const workspace = WorkspaceEntity(
      id: 'workspace-id',
      name: 'Downtown',
      address: 'Main St 1',
    );

    when(
      () => repository.findMineById('workspace-id'),
    ).thenAnswer((_) async => const Result.success(workspace));

    await controller.init();

    final state = store.state as WorkspaceDetailsStoreSuccessState;

    expect(state.workspace, workspace);
  });

  test('given the owner '
      'when they delete the workspace '
      'then it is deleted and they are moved on', () async {
    var wasMovedOn = false;

    when(
      () => repository.delete('workspace-id'),
    ).thenAnswer((_) async => const Result.success());

    await controller.delete(onDeleted: () => wasMovedOn = true);

    expect(wasMovedOn, isTrue);
    expect(store.isDeleting, isFalse);
    expect(store.deletionFailure, isNull);
  });

  test(
    'given an admin '
    'when they delete the workspace '
    'then the store says only the owner may, without reporting an error',
    () async {
      var wasMovedOn = false;

      when(() => repository.delete('workspace-id')).thenAnswer(
        (_) async => const Result.failure(WorkspaceAccessDeniedFailure()),
      );

      await controller.delete(onDeleted: () => wasMovedOn = true);

      expect(wasMovedOn, isFalse);
      expect(store.deletionFailure, isA<WorkspaceAccessDeniedFailure>());
    },
  );

  test('given deleting fails unexpectedly '
      'when they delete the workspace '
      'then the failure is shown and reported', () async {
    when(
      () => repository.delete('workspace-id'),
    ).thenAnswer((_) async => const Result.failure(TestFailure()));

    await expectLater(
      controller.delete(onDeleted: () {}),
      throwsA(isA<TestFailure>()),
    );
    expect(store.deletionFailure, isA<TestFailure>());
  });
}
