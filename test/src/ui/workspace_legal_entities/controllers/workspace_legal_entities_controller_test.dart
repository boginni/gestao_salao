import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart' hide TestFailure;
import 'package:gestao_salao/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao/src/domain/repositories/legal_entity_repository.dart';
import 'package:gestao_salao/src/ui/workspace_legal_entities/controllers/workspace_legal_entities_controller.dart';
import 'package:gestao_salao/src/ui/workspace_legal_entities/controllers/workspace_legal_entities_store.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../legal_entity_testing.dart';

class MockLegalEntityRepository extends Mock implements LegalEntityRepository {}

void main() {
  late MockLegalEntityRepository repository;
  late WorkspaceLegalEntitiesStore store;
  late WorkspaceLegalEntitiesController controller;

  setUp(() {
    repository = MockLegalEntityRepository();
    store = WorkspaceLegalEntitiesStore();
    controller = WorkspaceLegalEntitiesController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
    );
  });

  tearDown(() => store.dispose());

  test('given the workspace has no legal entity '
      'when init runs '
      'then the store is empty', () async {
    when(
      () => repository.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => const Result.success([]));

    await controller.init();

    expect(store.state, isA<WorkspaceLegalEntitiesStoreEmptyState>());
  });

  test('given the workspace has a legal entity '
      'when init runs '
      'then the store shows it', () async {
    when(
      () => repository.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => const Result.success([testLegalEntity]));

    await controller.init();

    final state = store.state as WorkspaceLegalEntitiesStoreSuccessState;
    expect(state.legalEntities, [testLegalEntity]);
  });

  test('given a worker opens the admin module '
      'when init runs '
      'then the store fails as denied without reporting an error', () async {
    when(() => repository.findByWorkspace('workspace-id')).thenAnswer(
      (_) async => const Result.failure(WorkspaceAccessDeniedFailure()),
    );

    await controller.init();

    final state = store.state as WorkspaceLegalEntitiesStoreFailureState;
    expect(state.failure, isA<WorkspaceAccessDeniedFailure>());
  });

  test('given legal entities are already shown '
      'when init runs again '
      'then the store never goes back to loading', () async {
    final shownStates = <WorkspaceLegalEntitiesStoreState>[];
    when(
      () => repository.findByWorkspace('workspace-id'),
    ).thenAnswer((_) async => const Result.success([testLegalEntity]));
    await controller.init();
    store.addListener(() => shownStates.add(store.state));

    await controller.init();

    expect(
      shownStates.whereType<WorkspaceLegalEntitiesStoreLoadingState>(),
      isEmpty,
    );
  });
}
