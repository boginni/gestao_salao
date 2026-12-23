@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(
    schemaName: 'test_catalog_item_datasource',
  );
  late Pool<void> database;
  late PostgresCatalogItemDatasource datasource;
  late String userId;
  late String workspaceId;

  CatalogItemParams paramsWith({
    CatalogItemKindEnum kind = CatalogItemKindEnum.service,
    String name = 'Corte',
    int priceCents = 12000,
  }) {
    return CatalogItemParams(
      kind: kind,
      name: name,
      description: '',
      priceCents: priceCents,
    );
  }

  Future<String> attachPhoto(String catalogItemId) async {
    final rows = await database.execute(
      Sql.named('''
        with new_file as (
          insert into sys_files (workspace_id, name, content_type, uploaded_by_user_id)
          values (@workspaceId::uuid, 'photo.jpg', 'image/jpeg', @userId::uuid)
          returning id, workspace_id
        ),
        new_variants as (
          insert into sys_file_variants (
            file_id, workspace_id, variant_type_id, bucket_path, size_bytes,
            width, height
          )
          select id, workspace_id, variant.type_id, variant.path, 1024, 64, 64
          from new_file,
            (values (1, 'files/corte.jpg'), (2, 'files/corte-icon.jpg'))
              as variant (type_id, path)
        ),
        new_link as (
          insert into ctl_item_n_files (item_id, file_id, workspace_id)
          select @catalogItemId::uuid, id, workspace_id from new_file
        )
        select id from new_file
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'userId': userId,
        'catalogItemId': catalogItemId,
      },
    );

    return rows.single.first.toString();
  }

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresCatalogItemDatasource(
      database,
      const PostgresChangeDatasource(),
    );
    userId = (await PostgresUserDatasource(database).saveSignIn(
      const VerifiedTokenEntity(firebaseUid: 'owner-uid', email: 'o@x.com'),
    )).id;
    workspaceId =
        (await PostgresWorkspaceDatasource(
              database,
              PostgresMemberDatasource(
                database,
                const PostgresChangeDatasource(),
              ),
              const PostgresChangeDatasource(),
            ).createWithOwner(
              const CreateWorkspaceParams(name: 'Downtown', address: ''),
              ownerUserId: userId,
            ))
            .id;
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test('given services and products '
      'when they are listed '
      'then services come first, each with its default price', () async {
    await datasource.insert(
      workspaceId,
      paramsWith(kind: CatalogItemKindEnum.product, name: 'Shampoo'),
      changedByUserId: userId,
    );
    await datasource.insert(
      workspaceId,
      paramsWith(name: 'Corte', priceCents: 15000),
      changedByUserId: userId,
    );

    final catalogItems = await datasource.findByWorkspace(workspaceId);

    expect(catalogItems.map((item) => item.name), ['Corte', 'Shampoo']);
    expect(catalogItems.first.priceCents, 15000);
  });

  test('given an item '
      'when its price changes '
      'then its one default price row holds the new price', () async {
    final catalogItem = await datasource.insert(
      workspaceId,
      paramsWith(),
      changedByUserId: userId,
    );

    final updated = await datasource.update(
      workspaceId,
      catalogItem.id,
      paramsWith(priceCents: 18000),
      changedByUserId: userId,
    );

    final priceRows = await database.execute(
      'select price_cents from ctl_price_table_n_items',
    );
    expect(updated?.priceCents, 18000);
    expect(priceRows.map((row) => row.first), [18000]);
  });

  test('given no such item '
      'when it is edited '
      'then nothing is found', () async {
    final updated = await datasource.update(
      workspaceId,
      '00000000-0000-0000-0000-000000000000',
      paramsWith(),
      changedByUserId: userId,
    );

    expect(updated, isNull);
  });

  test('given a workspace without a default price table '
      'when an item is saved '
      'then the save fails and no item is left', () async {
    await database.execute('delete from ctl_price_tables');

    final saving = datasource.insert(
      workspaceId,
      paramsWith(),
      changedByUserId: userId,
    );

    await expectLater(saving, throwsA(isA<ServerException>()));
    expect(await database.execute('select id from ctl_items'), isEmpty);
  });

  test('given an item '
      'when it is deleted '
      'then its price goes and its history keeps the last copy', () async {
    final catalogItem = await datasource.insert(
      workspaceId,
      paramsWith(),
      changedByUserId: userId,
    );

    final wasDeleted = await datasource.delete(
      workspaceId,
      catalogItem.id,
      changedByUserId: userId,
    );

    final priceRows = await database.execute(
      'select id from ctl_price_table_n_items',
    );
    final lastCopy = await database.execute(
      'select data from au_changes order by changed_at desc limit 1',
    );
    expect(wasDeleted, isTrue);
    expect(priceRows, isEmpty);
    expect(lastCopy.single.first, {
      'schemaVersion': 1,
      'kind': 'service',
      'name': 'Corte',
      'description': '',
      'defaultPriceCents': 12000,
      'measure': 'unit',
      'contentAmount': 1,
    });
  });

  test('given an item with a photo '
      'when the item is deleted '
      'then its link goes and the file stays for the cleanup', () async {
    final catalogItem = await datasource.insert(
      workspaceId,
      paramsWith(),
      changedByUserId: userId,
    );
    await attachPhoto(catalogItem.id);

    await datasource.delete(
      workspaceId,
      catalogItem.id,
      changedByUserId: userId,
    );

    final linkRows = await database.execute('select id from ctl_item_n_files');
    final variantRows = await database.execute(
      'select id from sys_file_variants',
    );
    expect(linkRows, isEmpty);
    expect(variantRows, hasLength(2));
  });

  test('given a file with an original '
      'when a second original is saved '
      'then the database refuses it', () async {
    final catalogItem = await datasource.insert(
      workspaceId,
      paramsWith(),
      changedByUserId: userId,
    );
    final fileId = await attachPhoto(catalogItem.id);

    final savingSecondOriginal = database.execute(
      Sql.named('''
        insert into sys_file_variants (
          file_id, workspace_id, variant_type_id, bucket_path, size_bytes
        )
        values (@fileId::uuid, @workspaceId::uuid, 1, 'files/other.jpg', 1)
      '''),
      parameters: {'fileId': fileId, 'workspaceId': workspaceId},
    );

    await expectLater(savingSecondOriginal, throwsA(isA<ServerException>()));
  });
}
