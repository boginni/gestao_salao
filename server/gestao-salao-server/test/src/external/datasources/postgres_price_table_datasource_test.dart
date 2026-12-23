@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_price_table_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(
    schemaName: 'test_price_table_datasource',
  );
  const changes = PostgresChangeDatasource();
  late Pool<void> database;
  late PostgresPriceTableDatasource datasource;
  late String userId;
  late String workspaceId;
  late String otherWorkspaceId;
  late String cutId;

  Future<String> createWorkspace(String name) async {
    final workspace =
        await PostgresWorkspaceDatasource(
          database,
          PostgresMemberDatasource(database, changes),
          changes,
        ).createWithOwner(
          CreateWorkspaceParams(name: name, address: ''),
          ownerUserId: userId,
        );

    return workspace.id;
  }

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresPriceTableDatasource(database, changes);
    userId = (await PostgresUserDatasource(database).saveSignIn(
      const VerifiedTokenEntity(firebaseUid: 'owner-uid', email: 'o@x.com'),
    )).id;
    workspaceId = await createWorkspace('Downtown');
    otherWorkspaceId = await createWorkspace('Beach');
    cutId = (await PostgresCatalogItemDatasource(database, changes).insert(
      workspaceId,
      const CatalogItemParams(
        kind: CatalogItemKindEnum.service,
        name: 'Corte',
        description: '',
        priceCents: 12000,
      ),
      changedByUserId: userId,
    )).id;
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test(
    'given a workspace '
    'when a price table is created '
    'then it starts with the default prices and lists after the default',
    () async {
      final priceTable = await datasource.insert(
        workspaceId,
        'Clube',
        changedByUserId: userId,
      );

      final priceTables = await datasource.findByWorkspace(workspaceId);
      final prices = await datasource.findPrices(workspaceId, priceTable.id);
      expect(priceTables.map((table) => '${table.name}:${table.isDefault}'), [
        'Tabela padrão:true',
        'Clube:false',
      ]);
      expect(prices.single.catalogItemId, cutId);
      expect(prices.single.priceCents, 12000);
    },
  );

  test('given a new table '
      'when an item gets its own price there '
      'then the default price stays as it was', () async {
    final priceTable = await datasource.insert(
      workspaceId,
      'Clube',
      changedByUserId: userId,
    );

    await datasource.setPrice(
      workspaceId,
      priceTable.id,
      cutId,
      9000,
      changedByUserId: userId,
    );

    final defaultTable = (await datasource.findByWorkspace(workspaceId)).first;
    final defaultPrices = await datasource.findPrices(
      workspaceId,
      defaultTable.id,
    );
    final clubPrices = await datasource.findPrices(workspaceId, priceTable.id);
    expect(defaultPrices.single.priceCents, 12000);
    expect(clubPrices.single.priceCents, 9000);
  });

  test('given a table of another workspace '
      'when a price is set or the table renamed through this one '
      'then nothing is found', () async {
    final otherTable = await datasource.insert(
      otherWorkspaceId,
      'Clube',
      changedByUserId: userId,
    );

    final itemPrice = await datasource.setPrice(
      workspaceId,
      otherTable.id,
      cutId,
      1,
      changedByUserId: userId,
    );
    final renamed = await datasource.rename(
      workspaceId,
      otherTable.id,
      'Taken',
      changedByUserId: userId,
    );

    expect(itemPrice, isNull);
    expect(renamed, isNull);
    expect(await datasource.exists(workspaceId, otherTable.id), isFalse);
  });

  test('given a table created, renamed and repriced '
      'when its history is read '
      'then each copy holds its name and prices', () async {
    final priceTable = await datasource.insert(
      workspaceId,
      'Clube',
      changedByUserId: userId,
    );
    await datasource.rename(
      workspaceId,
      priceTable.id,
      'Clube VIP',
      changedByUserId: userId,
    );
    await datasource.setPrice(
      workspaceId,
      priceTable.id,
      cutId,
      9000,
      changedByUserId: userId,
    );

    final rows = await database.execute(
      Sql.named('''
        select data from au_changes
        where record_id = @priceTableId::uuid
        order by changed_at
      '''),
      parameters: {'priceTableId': priceTable.id},
    );
    final copies = rows
        .map((row) => row.first! as Map<String, dynamic>)
        .toList();

    expect(copies.map((copy) => copy['name']), [
      'Clube',
      'Clube VIP',
      'Clube VIP',
    ]);
    expect(copies.first['pricesCentsByItemId'], {cutId: 12000});
    expect(copies.last['pricesCentsByItemId'], {cutId: 9000});
  });
}
