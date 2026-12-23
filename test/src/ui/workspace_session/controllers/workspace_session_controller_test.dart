import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao/src/domain/dto/entities/session_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/session_state_enum.dart';
import 'package:gestao_salao/src/domain/dto/params/session_item_params.dart';
import 'package:gestao_salao/src/domain/failures/invalid_route_params_failure.dart';
import 'package:gestao_salao/src/domain/failures/invalid_session_params_failure.dart';
import 'package:gestao_salao/src/domain/repositories/catalog_item_repository.dart';
import 'package:gestao_salao/src/domain/repositories/session_repository.dart';
import 'package:gestao_salao/src/ui/workspace_session/controllers/workspace_session_controller.dart';
import 'package:gestao_salao/src/ui/workspace_session/controllers/workspace_session_store.dart';
import 'package:mocktail/mocktail.dart';

class MockSessionRepository extends Mock implements SessionRepository {}

class MockCatalogItemRepository extends Mock implements CatalogItemRepository {}

void main() {
  late MockSessionRepository sessionRepository;
  late MockCatalogItemRepository catalogItemRepository;
  late WorkspaceSessionStore store;

  final session = SessionEntity(
    id: 'session-id',
    clientId: 'client-id',
    clientName: 'Ana Souza',
    state: SessionStateEnum.ongoing,
    observations: 'Colour 7.1',
    startedAt: DateTime(2026, 12, 23),
    finishedAt: null,
    createdAt: DateTime(2026, 12, 23),
    createdByEmail: 'owner@example.com',
    items: const [],
  );

  WorkspaceSessionController controllerFor({String? sessionId}) {
    return WorkspaceSessionController(
      sessionRepository,
      catalogItemRepository,
      store: store,
      workspaceId: 'workspace-id',
      sessionId: sessionId,
    );
  }

  setUpAll(() {
    registerFallbackValue(CatalogItemKindEnum.product);
    registerFallbackValue(
      const SessionItemParams(
        catalogItemId: '',
        name: '',
        quantityUsed: null,
        isTakenFromStock: false,
        observations: '',
      ),
    );
  });

  setUp(() {
    sessionRepository = MockSessionRepository();
    catalogItemRepository = MockCatalogItemRepository();
    store = WorkspaceSessionStore();

    when(
      () => sessionRepository.findById('workspace-id', 'session-id'),
    ).thenAnswer((_) async => Result.success(session));
    when(
      () => catalogItemRepository.findByWorkspace(
        'workspace-id',
        kind: any(named: 'kind'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
  });

  test('given a route without a session id '
      'when the page opens '
      'then it shows invalid params', () async {
    await controllerFor().init();

    final state = store.state as WorkspaceSessionStoreFailureState;
    expect(state.failure, isA<InvalidRouteParamsFailure>());
  });

  test(
    'given a session '
    'when the page opens '
    'then it shows the session, its observations and both kinds of items',
    () async {
      await controllerFor(sessionId: 'session-id').init();

      final state = store.state as WorkspaceSessionStoreSuccessState;
      expect(state.session, session);
      expect(store.observationsController.text, 'Colour 7.1');
      verify(
        () => catalogItemRepository.findByWorkspace(
          'workspace-id',
          kind: CatalogItemKindEnum.product,
        ),
      ).called(1);
      verify(
        () => catalogItemRepository.findByWorkspace(
          'workspace-id',
          kind: CatalogItemKindEnum.service,
        ),
      ).called(1);
    },
  );

  test('given an item the repository refuses '
      'when it is added '
      'then the failure is shown and the session stays', () async {
    final controller = controllerFor(sessionId: 'session-id');
    await controller.init();
    when(
      () => sessionRepository.addItem('workspace-id', 'session-id', any()),
    ).thenAnswer(
      (_) async =>
          Result.failure(InvalidSessionParamsFailure(StackTrace.current)),
    );

    await controller.addItem();

    expect(store.savingFailure, isA<InvalidSessionParamsFailure>());
    expect(store.isSaving, isFalse);
    expect(store.state, isA<WorkspaceSessionStoreSuccessState>());
  });
}
