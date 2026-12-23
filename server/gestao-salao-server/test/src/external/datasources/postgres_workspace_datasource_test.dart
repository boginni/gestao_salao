@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/catalog_item_kind_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/tax_regime_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/catalog_item_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/client_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/legal_entity_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/location_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/update_workspace_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_catalog_item_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_client_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_legal_entity_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_location_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(
    schemaName: 'test_workspace_datasource',
  );
  const changes = PostgresChangeDatasource();
  late Pool<void> database;
  late PostgresWorkspaceDatasource datasource;
  late String userId;

  const address = AddressEntity(
    postalCode: '01001000',
    street: 'Praça da Sé',
    number: '1',
    complement: '',
    district: 'Sé',
    city: 'São Paulo',
    state: 'SP',
  );

  Future<int> countOf(String tableName) async {
    final rows = await database.execute('select count(*) from $tableName');

    return rows.single.first! as int;
  }

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresWorkspaceDatasource(
      database,
      PostgresMemberDatasource(database, const PostgresChangeDatasource()),
      const PostgresChangeDatasource(),
    );
    userId = (await PostgresUserDatasource(database).saveSignIn(
      const VerifiedTokenEntity(firebaseUid: 'owner-uid', email: 'o@x.com'),
    )).id;
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test('given a new workspace '
      'when it is created '
      'then its creator owns it and it has one default price table', () async {
    final workspace = await datasource.createWithOwner(
      const CreateWorkspaceParams(name: 'Downtown', address: ''),
      ownerUserId: userId,
    );

    final role = await PostgresMemberDatasource(
      database,
      const PostgresChangeDatasource(),
    ).findRole(workspace.id, userId);
    final priceTableRows = await database.execute(
      'select name, is_default from ctl_price_tables',
    );
    expect(role, MemberRoleEnum.owner);
    expect(priceTableRows.map((row) => row.toColumnMap()), [
      {'name': 'Tabela padrão', 'is_default': true},
    ]);
  });

  test('given workspaces of several members '
      'when a user lists theirs '
      'then only their own come, by name', () async {
    final otherUserId = (await PostgresUserDatasource(database).saveSignIn(
      const VerifiedTokenEntity(firebaseUid: 'other-uid', email: 'x@x.com'),
    )).id;
    for (final name in ['Downtown', 'Beach']) {
      await datasource.createWithOwner(
        CreateWorkspaceParams(name: name, address: ''),
        ownerUserId: userId,
      );
    }
    await datasource.createWithOwner(
      const CreateWorkspaceParams(name: 'Not mine', address: ''),
      ownerUserId: otherUserId,
    );

    final workspaces = await datasource.findByMember(userId);

    expect(workspaces.map((workspace) => workspace.name), [
      'Beach',
      'Downtown',
    ]);
  });

  test('given a workspace with clients, PJs, items, locations and history '
      'when it is deleted '
      'then nothing of it is left, history included', () async {
    final workspaceId = (await datasource.createWithOwner(
      const CreateWorkspaceParams(name: 'Downtown', address: ''),
      ownerUserId: userId,
    )).id;
    await PostgresClientDatasource(database, changes).insert(
      workspaceId,
      const ClientParams(name: 'Ana', cpf: '', email: 'a@x.com', phone: ''),
      changedByUserId: userId,
    );
    final legalEntity =
        await PostgresLegalEntityDatasource(
          database,
          changes,
        ).insert(
          workspaceId,
          const LegalEntityParams(
            cnpj: '12ABC34501DE35',
            legalName: 'Salão Ana LTDA',
            tradeName: '',
            municipalRegistration: '',
            municipalityCode: '',
            taxRegime: TaxRegimeEnum.mei,
            address: address,
          ),
          changedByUserId: userId,
        );
    final catalogItem =
        await PostgresCatalogItemDatasource(
          database,
          changes,
        ).insert(
          workspaceId,
          const CatalogItemParams(
            kind: CatalogItemKindEnum.service,
            name: 'Corte',
            description: '',
            priceCents: 12000,
          ),
          changedByUserId: userId,
        );
    await PostgresLocationDatasource(
      database,
      const PostgresChangeDatasource(),
    ).insert(
      workspaceId,
      LocationParams(
        name: 'Centro',
        address: address,
        defaultLegalEntityId: legalEntity.id,
      ),
      changedByUserId: userId,
    );

    await database.execute(
      Sql.named('''
        with new_file as (
          insert into sys_files (workspace_id, name, content_type, uploaded_by_user_id)
          values (@workspaceId::uuid, 'photo.jpg', 'image/jpeg', @userId::uuid)
          returning id, workspace_id
        ),
        new_variant as (
          insert into sys_file_variants (
            file_id, workspace_id, variant_type_id, bucket_path, size_bytes
          )
          select id, workspace_id, 1, 'workspaces/x/files/corte.jpg', 2048
          from new_file
        )
        insert into ctl_item_n_files (item_id, file_id, workspace_id)
        select @itemId::uuid, id, workspace_id from new_file
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'userId': userId,
        'itemId': catalogItem.id,
      },
    );

    await datasource.delete(workspaceId);

    for (final tableName in [
      'ws_workspaces',
      'ac_workspace_n_users',
      'br_persons',
      'br_contacts',
      'br_addresses',
      'ctl_items',
      'ctl_price_tables',
      'ws_locations',
      'au_changes',
      'sys_files',
      'sys_file_variants',
      'ctl_item_n_files',
    ]) {
      expect(await countOf(tableName), 0, reason: tableName);
    }
  });

  test('given history of a workspace '
      'when it is changed or deleted outside a workspace deletion '
      'then the database refuses it', () async {
    final workspaceId = (await datasource.createWithOwner(
      const CreateWorkspaceParams(name: 'Downtown', address: ''),
      ownerUserId: userId,
    )).id;
    await PostgresClientDatasource(database, changes).insert(
      workspaceId,
      const ClientParams(name: 'Ana', cpf: '', email: '', phone: ''),
      changedByUserId: userId,
    );

    final changeCountBefore = await countOf('au_changes');

    await expectLater(
      database.execute("update au_changes set data = '{}'"),
      throwsA(isA<ServerException>()),
    );
    await expectLater(
      database.execute('delete from au_changes'),
      throwsA(isA<ServerException>()),
    );
    expect(await countOf('au_changes'), changeCountBefore);
  });

  test('given a new workspace '
      'when it is created '
      'then the owner has a placeholder person, settings and history', () async {
    final workspace = await datasource.createWithOwner(
      const CreateWorkspaceParams(name: 'Downtown', address: ''),
      ownerUserId: userId,
    );

    final ownerPersonRows = await database.execute(
      Sql.named('''
        select br_natural_persons.name
        from ac_workspace_n_users
        join br_natural_persons using (person_id, workspace_id)
        where ac_workspace_n_users.workspace_id = @workspaceId::uuid
      '''),
      parameters: {'workspaceId': workspace.id},
    );
    final changeRows = await database.execute(
      'select au_record_types.code from au_changes '
      'join au_record_types on au_record_types.id = au_changes.record_type_id '
      'order by au_record_types.code',
    );
    expect(ownerPersonRows.single.first, 'o@x.com');
    expect(await countOf('sys_workspace_settings'), 1);
    expect(changeRows.map((row) => row.first), ['member', 'workspace']);
  });

  test('given a workspace '
      'when it is renamed '
      'then its history keeps both names', () async {
    final workspace = await datasource.createWithOwner(
      const CreateWorkspaceParams(name: 'Downtown', address: ''),
      ownerUserId: userId,
    );

    await datasource.update(
      workspace.id,
      const UpdateWorkspaceParams(name: 'Uptown', address: ''),
      changedByUserId: userId,
    );

    final rows = await database.execute(
      Sql.named('''
        select data ->> 'name' from au_changes
        where record_id = @workspaceId::uuid
        order by changed_at
      '''),
      parameters: {'workspaceId': workspace.id},
    );
    expect(rows.map((row) => row.first), ['Downtown', 'Uptown']);
  });
}
