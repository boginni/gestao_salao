import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/session_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/session_state_enum.dart';
import 'package:gestao_salao/src/domain/dto/params/session_params.dart';
import 'package:gestao_salao/src/domain/failures/workspace_access_denied_failure.dart';
import 'package:gestao_salao/src/domain/repositories/session_repository.dart';
import 'package:gestao_salao/src/ui/client_sessions/controllers/client_sessions_controller.dart';
import 'package:gestao_salao/src/ui/client_sessions/controllers/client_sessions_store.dart';
import 'package:mocktail/mocktail.dart';

class MockSessionRepository extends Mock implements SessionRepository {}

void main() {
  late MockSessionRepository repository;
  late ClientSessionsStore store;
  late ClientSessionsController controller;

  final session = SessionEntity(
    id: 'session-id',
    clientId: 'client-id',
    clientName: 'Ana Souza',
    state: SessionStateEnum.ongoing,
    observations: '',
    startedAt: DateTime(2026, 12, 23),
    finishedAt: null,
    createdAt: DateTime(2026, 12, 23),
    createdByEmail: 'owner@example.com',
    items: const [],
  );

  setUpAll(() {
    registerFallbackValue(
      const SessionParams(state: SessionStateEnum.ongoing, observations: ''),
    );
  });

  setUp(() {
    repository = MockSessionRepository();
    store = ClientSessionsStore();
    controller = ClientSessionsController(
      repository,
      store: store,
      workspaceId: 'workspace-id',
      clientId: 'client-id',
    );
  });

  test('given the client has a session '
      'when the history loads '
      'then it is shown', () async {
    when(
      () => repository.findByClient('workspace-id', 'client-id'),
    ).thenAnswer((_) async => Result.success([session]));

    await controller.init();

    final state = store.state as ClientSessionsStoreSuccessState;
    expect(state.sessions, [session]);
  });

  test('given the server accepts it '
      'when a session is created '
      'then it starts ongoing and its id is given back', () async {
    String? createdSessionId;
    when(
      () => repository.create('workspace-id', 'client-id', any()),
    ).thenAnswer((_) async => Result.success(session));

    await controller.createSession(
      onCreated: (sessionId) => createdSessionId = sessionId,
    );

    final sentParams =
        verify(
              () =>
                  repository.create('workspace-id', 'client-id', captureAny()),
            ).captured.single
            as SessionParams;
    expect(sentParams.state, SessionStateEnum.ongoing);
    expect(createdSessionId, 'session-id');
    expect(store.isCreating, isFalse);
  });

  test('given the user may not change this workspace '
      'when a session is created '
      'then the failure is shown and nothing opens', () async {
    String? createdSessionId;
    when(
      () => repository.create('workspace-id', 'client-id', any()),
    ).thenAnswer(
      (_) async =>
          Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current)),
    );

    await controller.createSession(
      onCreated: (sessionId) => createdSessionId = sessionId,
    );

    expect(store.creationFailure, isA<WorkspaceAccessDeniedFailure>());
    expect(createdSessionId, isNull);
  });
}
