import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/dto/entities/workspace_entity.dart';
import 'package:gestao_salao/src/domain/failures/invalid_route_params_failure.dart';
import 'package:gestao_salao/src/domain/repositories/workspace_repository.dart';
import 'package:gestao_salao/src/ui/workspace_edition/controllers/workspace_edition_controller.dart';
import 'package:gestao_salao/src/ui/workspace_edition/controllers/workspace_edition_store.dart';
import 'package:mocktail/mocktail.dart';

class MockWorkspaceRepository extends Mock implements WorkspaceRepository {}

void main() {
  late MockWorkspaceRepository repository;
  late WorkspaceEditionStore store;

  setUp(() {
    repository = MockWorkspaceRepository();
    store = WorkspaceEditionStore();
  });

  tearDown(() => store.dispose());

  test('given the workspace exists '
      'when init runs '
      'then the form is filled with its name and address', () async {
    const workspace = WorkspaceEntity(
      id: 'workspace-id',
      name: 'Downtown',
      address: 'Main St 1',
    );
    final controller = WorkspaceEditionController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
    );

    when(
      () => repository.findMineById('workspace-id'),
    ).thenAnswer((_) async => const Result.success(workspace));

    await controller.init();

    expect(store.state, isA<WorkspaceEditionStoreSuccessState>());
    expect(store.nameController.text, 'Downtown');
    expect(store.addressController.text, 'Main St 1');
  });

  test('given the page address has no workspace id '
      'when init runs '
      'then the store fails with invalid route params', () async {
    final controller = WorkspaceEditionController(
      repository,
      store: store,
      workspaceId: null,
    );

    await controller.init();

    final state = store.state as WorkspaceEditionStoreFailureState;

    expect(state.failure, isA<InvalidRouteParamsFailure>());
    verifyZeroInteractions(repository);
  });

  test('given loading fails '
      'when init runs '
      'then the store fails and the failure is reported', () async {
    final controller = WorkspaceEditionController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
    );

    when(
      () => repository.findMineById('workspace-id'),
    ).thenAnswer((_) async => const Result.failure(TestFailure()));

    await expectLater(controller.init(), throwsA(isA<TestFailure>()));
    expect(store.state, isA<WorkspaceEditionStoreFailureState>());
  });
}
