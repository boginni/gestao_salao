@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/address_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/location_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_location_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(
    schemaName: 'test_location_datasource',
  );
  const changes = PostgresChangeDatasource();
  late Pool<void> database;
  late PostgresLocationDatasource datasource;
  late String userId;
  late String workspaceId;

  LocationParams paramsWith(String name) {
    return LocationParams(
      name: name,
      address: const AddressEntity(
        postalCode: '01001000',
        street: 'Praça da Sé',
        number: '1',
        complement: '',
        district: 'Sé',
        city: 'São Paulo',
        state: 'SP',
      ),
      defaultLegalEntityId: null,
    );
  }

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresLocationDatasource(database, changes);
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
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test('given a location saved and renamed '
      'when the list and its history are read '
      'then the list shows the new name and the history both', () async {
    final location = await datasource.insert(
      workspaceId,
      paramsWith('Centro'),
      changedByUserId: userId,
    );

    await datasource.update(
      workspaceId,
      location.id,
      paramsWith('Centro Histórico'),
      changedByUserId: userId,
    );

    final locations = await datasource.findByWorkspace(workspaceId);
    final rows = await database.execute(
      Sql.named('''
        select data ->> 'name' from au_changes
        where record_id = @locationId::uuid
        order by changed_at
      '''),
      parameters: {'locationId': location.id},
    );
    expect(locations.single.name, 'Centro Histórico');
    expect(locations.single.address.city, 'São Paulo');
    expect(rows.map((row) => row.first), ['Centro', 'Centro Histórico']);
  });
}
