@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/stock_movement_direction_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/stock_movement_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_stock_movement_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(
    schemaName: 'test_stock_movement_datasource',
  );
  const changes = PostgresChangeDatasource();
  late Pool<void> database;
  late PostgresStockMovementDatasource datasource;
  late String userId;
  late String workspaceId;
  late String productId;

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresStockMovementDatasource(database);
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
    productId = (await PostgresCatalogItemDatasource(database, changes).insert(
      workspaceId,
      const CatalogItemParams(
        kind: CatalogItemKindEnum.product,
        name: 'Shampoo',
        description: '',
        priceCents: 3000,
      ),
      changedByUserId: userId,
    )).id;
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test('given stock that came in and then went out '
      'when the movements of the product are listed '
      'then both come back, the newest first, with who made them', () async {
    await datasource.insert(
      workspaceId,
      productId,
      const StockMovementParams(
        direction: StockMovementDirectionEnum.incoming,
        quantity: 10,
        reason: 'Compra',
      ),
      createdByUserId: userId,
    );
    final saved = await datasource.insert(
      workspaceId,
      productId,
      const StockMovementParams(
        direction: StockMovementDirectionEnum.outgoing,
        quantity: 3,
        reason: '',
      ),
      createdByUserId: userId,
    );

    final movements = await datasource.findByItem(workspaceId, productId);

    expect(saved.direction, StockMovementDirectionEnum.outgoing);
    expect(saved.createdByEmail, 'o@x.com');
    expect(movements.map((movement) => movement.quantity), [3, 10]);
  });

  test('given another workspace '
      'when it lists the movements of the product '
      'then there are none', () async {
    await datasource.insert(
      workspaceId,
      productId,
      const StockMovementParams(
        direction: StockMovementDirectionEnum.incoming,
        quantity: 1,
        reason: '',
      ),
      createdByUserId: userId,
    );

    final movements = await datasource.findByItem(
      '00000000-0000-0000-0000-000000000000',
      productId,
    );

    expect(movements, isEmpty);
  });

  test('given movements of a product '
      'when every movement of the workspace is listed '
      'then they come with the name of the product', () async {
    await datasource.insert(
      workspaceId,
      productId,
      const StockMovementParams(
        direction: StockMovementDirectionEnum.incoming,
        quantity: 4,
        reason: '',
      ),
      createdByUserId: userId,
    );

    final movements = await datasource.findByWorkspace(workspaceId);

    expect(movements.single.itemName, 'Shampoo');
  });
}
