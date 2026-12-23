@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/measure_type_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/session_state_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/client_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/session_item_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/session_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_client_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_session_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(schemaName: 'test_sessions');
  const changes = PostgresChangeDatasource();
  late Pool<void> database;
  late PostgresSessionDatasource datasource;
  late String userId;
  late String workspaceId;
  late String clientId;
  late String shampooId;

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresSessionDatasource(database, changes);
    userId = (await PostgresUserDatasource(database).saveSignIn(
      const VerifiedTokenEntity(firebaseUid: 'owner-uid', email: 'o@x.com'),
    )).id;
    workspaceId =
        (await PostgresWorkspaceDatasource(
              database,
              PostgresMemberDatasource(database, changes),
              changes,
            ).createWithOwner(
              const CreateWorkspaceParams(name: 'Downtown', address: ''),
              ownerUserId: userId,
            ))
            .id;
    clientId = (await PostgresClientDatasource(database, changes).insert(
      workspaceId,
      const ClientParams(name: 'Ana', cpf: '', email: '', phone: ''),
      changedByUserId: userId,
    )).id;
    shampooId = (await PostgresCatalogItemDatasource(database, changes).insert(
      workspaceId,
      const CatalogItemParams(
        kind: CatalogItemKindEnum.product,
        name: 'Shampoo',
        description: '',
        priceCents: 3000,
        measure: MeasureTypeEnum.milliliter,
        contentAmount: 1000,
      ),
      changedByUserId: userId,
    )).id;
  });

  tearDown(() async {
    await testDatabase.close();
  });

  Future<String> createOngoingSession() async {
    final session = await datasource.insert(
      workspaceId,
      clientId,
      const SessionParams(
        state: SessionStateEnum.ongoing,
        observations: 'Mechas',
      ),
      changedByUserId: userId,
    );

    return session.id;
  }

  test('given an ongoing session '
      'when it is created '
      'then it has started, has not finished and names the client', () async {
    final sessionId = await createOngoingSession();

    final session = await datasource.findById(workspaceId, sessionId);

    expect(session?.clientName, 'Ana');
    expect(session?.state, SessionStateEnum.ongoing);
    expect(session?.startedAt, isNotNull);
    expect(session?.finishedAt, isNull);
  });

  test(
    'given 30 ml of a 1000 ml shampoo taken from stock '
    'when it is added to a session '
    'then the item keeps the measure and stock gets a movement out',
    () async {
      final sessionId = await createOngoingSession();

      final session = await datasource.insertItem(
        workspaceId,
        sessionId,
        SessionItemParams(
          catalogItemId: shampooId,
          name: 'Shampoo',
          quantityUsed: 30,
          isTakenFromStock: true,
          observations: '',
        ),
        changedByUserId: userId,
      );
      final movementRows = await database.execute(
        Sql.named('''
        select ctl_movement_directions.code, quantity, reason
        from ctl_stock_movements
        join ctl_movement_directions
          on ctl_movement_directions.id = ctl_stock_movements.direction_id
        where item_id = @itemId::uuid
      '''),
        parameters: {'itemId': shampooId},
      );

      final usedShampoo = session!.items.single;
      expect(usedShampoo.quantityUsed, 30);
      expect(usedShampoo.measure, 'milliliter');
      expect(usedShampoo.isTakenFromStock, isTrue);
      expect(movementRows.single, ['outgoing', 30, 'Ana']);
    },
  );

  test('given a session with a free text item '
      'when it is completed '
      'then it finishes and the history keeps both copies', () async {
    final sessionId = await createOngoingSession();
    await datasource.insertItem(
      workspaceId,
      sessionId,
      const SessionItemParams(
        catalogItemId: '',
        name: 'Toner 7.1, da cliente',
        quantityUsed: null,
        isTakenFromStock: false,
        observations: '',
      ),
      changedByUserId: userId,
    );

    final session = await datasource.update(
      workspaceId,
      sessionId,
      const SessionParams(
        state: SessionStateEnum.completed,
        observations: 'Mechas',
      ),
      changedByUserId: userId,
    );
    final changeRows = await database.execute(
      Sql.named('''
        select data from au_changes
        where record_id = @sessionId::uuid order by changed_at, id
      '''),
      parameters: {'sessionId': sessionId},
    );

    expect(session?.finishedAt, isNotNull);
    expect(session?.items.single.catalogItemId, isEmpty);
    expect(changeRows, hasLength(3));
  });

  test('given another client in the session list '
      'when one client sessions are listed '
      'then only theirs come', () async {
    await createOngoingSession();
    final otherClientId =
        (await PostgresClientDatasource(database, changes).insert(
          workspaceId,
          const ClientParams(name: 'Bia', cpf: '', email: '', phone: ''),
          changedByUserId: userId,
        )).id;

    final otherSessions = await datasource.findByClient(
      workspaceId,
      otherClientId,
    );

    expect(otherSessions, isEmpty);
  });
}
