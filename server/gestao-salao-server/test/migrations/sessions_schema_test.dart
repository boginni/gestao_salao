@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/client_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_client_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../postgres_test_database.dart';

/// Rules the schema enforces on sessions and bookings, which no datasource
/// uses yet.
void main() {
  final testDatabase = PostgresTestDatabase(schemaName: 'test_session_rules');
  const changes = PostgresChangeDatasource();
  late Pool<void> database;
  late String userId;
  late String workspaceId;
  late String sessionId;

  Future<String> createItem() async {
    final catalogItem = await PostgresCatalogItemDatasource(database, changes)
        .insert(
          workspaceId,
          const CatalogItemParams(
            kind: CatalogItemKindEnum.product,
            name: 'Shampoo',
            description: '',
            priceCents: 1000,
          ),
          changedByUserId: userId,
        );

    return catalogItem.id;
  }

  Future<String> insertReturningId(
    String sqlText,
    Map<String, Object?> parameters,
  ) async {
    final rows = await database.execute(
      Sql.named(sqlText),
      parameters: parameters,
    );

    return rows.single.toColumnMap()['id'] as String;
  }

  Future<String> addUsedItem({
    required String name,
    String? itemId,
    String? stockMovementId,
  }) {
    return insertReturningId(
      '''
        insert into sc_session_n_items (
          session_id, workspace_id, item_id, name, stock_movement_id
        )
        values (
          @sessionId::uuid, @workspaceId::uuid, @itemId::uuid, @name,
          @stockMovementId::uuid
        )
        returning id::text
      ''',
      {
        'sessionId': sessionId,
        'workspaceId': workspaceId,
        'itemId': itemId,
        'name': name,
        'stockMovementId': stockMovementId,
      },
    );
  }

  Future<String> addBooking({
    required String startsAt,
    required String endsAt,
    String? replacesBookingId,
  }) {
    return insertReturningId(
      '''
        insert into sc_bookings (
          workspace_id, session_id, starts_at, ends_at, replaces_booking_id,
          created_by_user_id
        )
        values (
          @workspaceId::uuid, @sessionId::uuid, @startsAt::timestamptz,
          @endsAt::timestamptz, @replacesBookingId::uuid, @userId::uuid
        )
        returning id::text
      ''',
      {
        'workspaceId': workspaceId,
        'sessionId': sessionId,
        'startsAt': startsAt,
        'endsAt': endsAt,
        'replacesBookingId': replacesBookingId,
        'userId': userId,
      },
    );
  }

  setUp(() async {
    database = await testDatabase.open();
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
    final client = await PostgresClientDatasource(database, changes).insert(
      workspaceId,
      const ClientParams(name: 'Ana', cpf: '', email: '', phone: ''),
      changedByUserId: userId,
    );
    sessionId = await insertReturningId(
      '''
        insert into sc_sessions (
          workspace_id, client_person_id, created_by_user_id
        )
        values (@workspaceId::uuid, @clientId::uuid, @userId::uuid)
        returning id::text
      ''',
      {'workspaceId': workspaceId, 'clientId': client.id, 'userId': userId},
    );
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test('given a session '
      'when a product the client brought is added as free text '
      'then it is kept without a catalog item', () async {
    final usedItemId = await addUsedItem(name: 'Toner 7.1, da cliente');

    expect(usedItemId, isNotEmpty);
  });

  test('given a used item without a catalog item '
      'when it is linked to a stock movement '
      'then the database refuses it', () async {
    final itemId = await createItem();
    final stockMovementId = await insertReturningId(
      '''
        insert into ctl_stock_movements (
          workspace_id, item_id, direction_id, quantity, created_by_user_id
        )
        values (@workspaceId::uuid, @itemId::uuid, 2, 30, @userId::uuid)
        returning id::text
      ''',
      {'workspaceId': workspaceId, 'itemId': itemId, 'userId': userId},
    );

    await expectLater(
      addUsedItem(name: 'Shampoo', stockMovementId: stockMovementId),
      throwsA(isA<ServerException>()),
    );
  });

  test('given a used shampoo '
      'when the shampoo is deleted from the catalog '
      'then the session keeps its name', () async {
    final itemId = await createItem();
    final usedItemId = await addUsedItem(name: 'Shampoo', itemId: itemId);

    await database.execute(
      Sql.named('delete from ctl_items where id = @itemId::uuid'),
      parameters: {'itemId': itemId},
    );
    final rows = await database.execute(
      Sql.named('''
        select name, item_id from sc_session_n_items where id = @id::uuid
      '''),
      parameters: {'id': usedItemId},
    );

    final columns = rows.single.toColumnMap();
    expect(columns['name'], 'Shampoo');
    expect(columns['item_id'], isNull);
  });

  test('given a booking '
      'when it is rebooked twice from the same one '
      'then the database refuses the second', () async {
    final firstBookingId = await addBooking(
      startsAt: '2026-12-23T10:00:00Z',
      endsAt: '2026-12-23T11:00:00Z',
    );

    await addBooking(
      startsAt: '2026-12-24T10:00:00Z',
      endsAt: '2026-12-24T11:00:00Z',
      replacesBookingId: firstBookingId,
    );

    await expectLater(
      addBooking(
        startsAt: '2026-12-25T10:00:00Z',
        endsAt: '2026-12-25T11:00:00Z',
        replacesBookingId: firstBookingId,
      ),
      throwsA(isA<ServerException>()),
    );
  });

  test('given a booking ending before it starts '
      'when it is saved '
      'then the database refuses it', () async {
    await expectLater(
      addBooking(
        startsAt: '2026-12-23T11:00:00Z',
        endsAt: '2026-12-23T10:00:00Z',
      ),
      throwsA(isA<ServerException>()),
    );
  });
}
