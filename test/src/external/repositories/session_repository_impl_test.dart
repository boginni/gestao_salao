import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_salao/src/domain/dto/entities/session_entity.dart';
import 'package:gestao_salao/src/domain/dto/entities/session_state_enum.dart';
import 'package:gestao_salao/src/domain/dto/params/session_item_params.dart';
import 'package:gestao_salao/src/domain/failures/invalid_session_params_failure.dart';
import 'package:gestao_salao/src/external/datasources/session_datasource.dart';
import 'package:gestao_salao/src/external/repositories/session_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockSessionDatasource extends Mock implements SessionDatasource {}

void main() {
  late MockSessionDatasource datasource;
  late SessionRepositoryImpl repository;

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
    datasource = MockSessionDatasource();
    repository = SessionRepositoryImpl(datasource);
  });

  test('given free text taken from stock '
      'when the item is added '
      'then it is refused without calling the server', () async {
    final result = await repository.addItem(
      'workspace-id',
      'session-id',
      const SessionItemParams(
        catalogItemId: '',
        name: 'Toner 7.1',
        quantityUsed: 30,
        isTakenFromStock: true,
        observations: '',
      ),
    );

    expect(result.failure, isA<InvalidSessionParamsFailure>());
    verifyNever(() => datasource.addItem(any(), any(), any()));
  });

  test('given a product taken from stock with no amount '
      'when the item is added '
      'then it is refused', () async {
    final result = await repository.addItem(
      'workspace-id',
      'session-id',
      const SessionItemParams(
        catalogItemId: 'item-id',
        name: '',
        quantityUsed: null,
        isTakenFromStock: true,
        observations: '',
      ),
    );

    expect(result.failure, isA<InvalidSessionParamsFailure>());
  });

  test('given free text with spaces around it '
      'when the item is added '
      'then the server gets it trimmed', () async {
    when(
      () => datasource.addItem('workspace-id', 'session-id', any()),
    ).thenAnswer((_) async => session);

    final result = await repository.addItem(
      'workspace-id',
      'session-id',
      const SessionItemParams(
        catalogItemId: '',
        name: ' Toner 7.1 ',
        quantityUsed: null,
        isTakenFromStock: false,
        observations: ' brought by the client ',
      ),
    );

    final sentParams =
        verify(
              () => datasource.addItem(
                'workspace-id',
                'session-id',
                captureAny(),
              ),
            ).captured.single
            as SessionItemParams;
    expect(result.isSuccess, isTrue);
    expect(sentParams.name, 'Toner 7.1');
    expect(sentParams.observations, 'brought by the client');
  });
}
