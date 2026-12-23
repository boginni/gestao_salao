@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/client_params.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_client_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(
    schemaName: 'test_client_datasource',
  );
  late Pool<void> database;
  late PostgresClientDatasource datasource;
  late String userId;
  late String workspaceId;
  late String otherWorkspaceId;

  const ana = ClientParams(
    name: 'Ana',
    cpf: '12345678909',
    email: 'ana@example.com',
    phone: '11999990000',
  );

  Future<List<Map<String, dynamic>>> changesOf(String clientId) async {
    final rows = await database.execute(
      Sql.named('''
        select au_change_types.code as change_type, au_changes.data
        from au_changes
        join au_change_types on au_change_types.id = au_changes.change_type_id
        where au_changes.record_id::text = @clientId
        order by au_changes.changed_at
      '''),
      parameters: {'clientId': clientId},
    );

    return rows.map((row) => row.toColumnMap()).toList();
  }

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresClientDatasource(
      database,
      const PostgresChangeDatasource(),
    );
    final user = await PostgresUserDatasource(database).saveSignIn(
      const VerifiedTokenEntity(firebaseUid: 'owner-uid', email: 'o@x.com'),
    );
    userId = user.id;
    final workspaces = PostgresWorkspaceDatasource(
      database,
      PostgresMemberDatasource(database, const PostgresChangeDatasource()),
      const PostgresChangeDatasource(),
    );
    workspaceId = (await workspaces.createWithOwner(
      const CreateWorkspaceParams(name: 'Downtown', address: ''),
      ownerUserId: userId,
    )).id;
    otherWorkspaceId = (await workspaces.createWithOwner(
      const CreateWorkspaceParams(name: 'Beach', address: ''),
      ownerUserId: userId,
    )).id;
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test('given a new client with email and phone '
      'when it is saved '
      'then it is listed with both contacts', () async {
    await datasource.insert(workspaceId, ana, changedByUserId: userId);

    final clients = await datasource.findByWorkspace(workspaceId);

    expect(clients.single.name, 'Ana');
    expect(clients.single.email, 'ana@example.com');
    expect(clients.single.phone, '11999990000');
  });

  test('given a client of one workspace '
      'when another workspace lists or edits it '
      'then it sees nothing and changes nothing', () async {
    final client = await datasource.insert(
      workspaceId,
      ana,
      changedByUserId: userId,
    );

    final otherClients = await datasource.findByWorkspace(otherWorkspaceId);
    final editedFromOther = await datasource.update(
      otherWorkspaceId,
      client.id,
      const ClientParams(name: 'Taken', cpf: '', email: '', phone: ''),
      changedByUserId: userId,
    );

    expect(otherClients, isEmpty);
    expect(editedFromOther, isNull);
    expect((await datasource.findByWorkspace(workspaceId)).single.name, 'Ana');
  });

  test('given a client '
      'when its email is changed and its phone cleared '
      'then only the new email remains', () async {
    final client = await datasource.insert(
      workspaceId,
      ana,
      changedByUserId: userId,
    );

    await datasource.update(
      workspaceId,
      client.id,
      const ClientParams(
        name: 'Ana Souza',
        cpf: '12345678909',
        email: 'new@example.com',
        phone: '',
      ),
      changedByUserId: userId,
    );

    final contactRows = await database.execute('select value from br_contacts');
    final clients = await datasource.findByWorkspace(workspaceId);
    expect(contactRows.map((row) => row.first), ['new@example.com']);
    expect(clients.single.name, 'Ana Souza');
    expect(clients.single.phone, '');
  });

  test(
    'given a client '
    'when it is deleted '
    'then its person and contacts go, and a second delete finds nothing',
    () async {
      final client = await datasource.insert(
        workspaceId,
        ana,
        changedByUserId: userId,
      );

      final wasDeleted = await datasource.delete(
        workspaceId,
        client.id,
        changedByUserId: userId,
      );
      final wasDeletedAgain = await datasource.delete(
        workspaceId,
        client.id,
        changedByUserId: userId,
      );

      final personRows = await database.execute(
        Sql.named('select id from br_persons where id = @clientId::uuid'),
        parameters: {'clientId': client.id},
      );
      final contactRows = await database.execute('select id from br_contacts');
      expect(wasDeleted, isTrue);
      expect(wasDeletedAgain, isFalse);
      expect(personRows, isEmpty);
      expect(contactRows, isEmpty);
    },
  );

  test('given a client created, edited and deleted '
      'when its history is read '
      'then each step is there with a full copy', () async {
    final client = await datasource.insert(
      workspaceId,
      ana,
      changedByUserId: userId,
    );
    await datasource.update(
      workspaceId,
      client.id,
      const ClientParams(name: 'Ana Souza', cpf: '', email: '', phone: ''),
      changedByUserId: userId,
    );
    await datasource.delete(workspaceId, client.id, changedByUserId: userId);

    final changes = await changesOf(client.id);

    expect(changes.map((change) => change['change_type']), [
      'created',
      'updated',
      'deleted',
    ]);
    expect(changes.first['data'], {
      'schemaVersion': 1,
      'personType': 'natural',
      'roles': ['client'],
      'name': 'Ana',
      'cpf': '12345678909',
      'contacts': {'email': 'ana@example.com', 'phone': '11999990000'},
    });
    expect(changes.last['data']['name'], 'Ana Souza');
  });
}
