import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao/src/domain/repositories/workspace_repository.dart';
import 'package:gestao_salao/src/ui/workspaces/controllers/workspaces_controller.dart';
import 'package:gestao_salao/src/ui/workspaces/controllers/workspaces_store.dart';
import 'package:mocktail/mocktail.dart';

class MockWorkspaceRepository extends Mock implements WorkspaceRepository {}

void main() {
  const downtown = WorkspaceEntity(
    id: 'downtown',
    name: 'Downtown',
    address: '100 Main Street',
  );

  late MockWorkspaceRepository repository;
  late WorkspacesStore store;
  late WorkspacesController controller;

  setUp(() {
    repository = MockWorkspaceRepository();
    store = WorkspacesStore();
    controller = WorkspacesController(repository, store: store);
  });

  test('given a new store '
      'when nothing ran yet '
      'then it is initial', () {
    expect(store.state, isA<WorkspacesStoreInitialState>());
  });

  test('given the user has workspaces '
      'when init runs '
      'then the state is success with them', () async {
    when(
      repository.findMine,
    ).thenAnswer((_) async => const Result.success([downtown]));

    await controller.init();

    final state = store.state as WorkspacesStoreSuccessState;

    expect(state.workspaces, [downtown]);
  });

  test('given the user has no workspace '
      'when init runs '
      'then the state is empty', () async {
    when(
      repository.findMine,
    ).thenAnswer((_) async => const Result.success([]));

    await controller.init();

    expect(store.state, isA<WorkspacesStoreEmptyState>());
  });

  test('given the repository fails '
      'when init runs '
      'then the state is failure and the error is thrown', () async {
    when(
      repository.findMine,
    ).thenAnswer((_) async => const Result.failure(TestFailure()));

    await expectLater(controller.init(), throwsA(isA<TestFailure>()));

    expect(store.state, isA<WorkspacesStoreFailureState>());
  });
}
