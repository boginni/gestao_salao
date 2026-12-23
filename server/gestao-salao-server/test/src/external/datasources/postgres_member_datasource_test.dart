@Tags(['postgres'])
library;

import 'package:gestao_salao_server/src/domain/dto/entities/firebase_account_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/member_role_enum.dart';
import 'package:gestao_salao_server/src/domain/dto/entities/verified_token_entity.dart';
import 'package:gestao_salao_server/src/domain/dto/params/create_workspace_params.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_member_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_user_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_workspace_datasource.dart';
import 'package:gestao_salao_server/src/external/datasources/postgres_change_datasource.dart';
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import '../../../postgres_test_database.dart';

void main() {
  final testDatabase = PostgresTestDatabase(
    schemaName: 'test_member_datasource',
  );
  late Pool<void> database;
  late PostgresMemberDatasource datasource;
  late String ownerId;
  late String workerId;
  late String workspaceId;

  setUp(() async {
    database = await testDatabase.open();
    datasource = PostgresMemberDatasource(
      database,
      const PostgresChangeDatasource(),
    );
    ownerId = (await PostgresUserDatasource(database).saveSignIn(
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
              ownerUserId: ownerId,
            ))
            .id;
    workerId = await datasource.saveKnownUser(
      const FirebaseAccountEntity(firebaseUid: 'worker-uid', email: 'w@x.com'),
    );
  });

  tearDown(() async {
    await testDatabase.close();
  });

  test('given a known user '
      'when they are added as a worker and promoted '
      'then the list shows them as admin', () async {
    await datasource.insertMember(
      workspaceId,
      userId: workerId,
      role: MemberRoleEnum.worker,
      personName: 'Bia',
      changedByUserId: ownerId,
    );

    await datasource.updateRole(
      workspaceId,
      userId: workerId,
      role: MemberRoleEnum.admin,
      changedByUserId: ownerId,
    );

    final members = await datasource.findByWorkspace(workspaceId);
    expect(members.map((member) => '${member.email}:${member.role.name}'), [
      'o@x.com:owner',
      'w@x.com:admin',
    ]);
  });

  test('given a member '
      'when they are added again '
      'then nothing is added and their role stays', () async {
    await datasource.insertMember(
      workspaceId,
      userId: workerId,
      role: MemberRoleEnum.worker,
      personName: 'Bia',
      changedByUserId: ownerId,
    );

    final addedAgain = await datasource.insertMember(
      workspaceId,
      userId: workerId,
      role: MemberRoleEnum.admin,
      personName: 'Bia',
      changedByUserId: ownerId,
    );

    expect(addedAgain, isNull);
    expect(
      await datasource.findRole(workspaceId, workerId),
      MemberRoleEnum.worker,
    );
  });

  test('given ids that are not uuids '
      'when a role is looked up '
      'then none is found instead of failing', () async {
    expect(await datasource.findRole('not-a-uuid', 'nor-this'), isNull);
  });

  test('given an unknown role code '
      'when a member is saved with it '
      'then the database refuses it', () async {
    final saving = database.execute(
      Sql.named('''
        insert into ac_workspace_n_users (workspace_id, user_id, role_id)
        values (
          @workspaceId::uuid,
          @userId::uuid,
          (select id from ac_member_roles where code = 'boss')
        )
      '''),
      parameters: {'workspaceId': workspaceId, 'userId': workerId},
    );

    await expectLater(saving, throwsA(isA<ServerException>()));
  });

  test('given a member '
      'when they are removed '
      'then they have no role', () async {
    await datasource.insertMember(
      workspaceId,
      userId: workerId,
      role: MemberRoleEnum.worker,
      personName: 'Bia',
      changedByUserId: ownerId,
    );

    await datasource.deleteMember(
      workspaceId,
      userId: workerId,
      changedByUserId: ownerId,
    );

    expect(await datasource.findRole(workspaceId, workerId), isNull);
  });

  test('given an invited user with a name '
      'when they are added '
      'then the workspace keeps a person with that name', () async {
    await datasource.insertMember(
      workspaceId,
      userId: workerId,
      role: MemberRoleEnum.worker,
      personName: 'Bia Lima',
      changedByUserId: ownerId,
    );

    final rows = await database.execute(
      Sql.named('''
        select br_natural_persons.name
        from ac_workspace_n_users
        join br_natural_persons using (person_id, workspace_id)
        where ac_workspace_n_users.user_id = @userId::uuid
      '''),
      parameters: {'userId': workerId},
    );
    expect(rows.single.first, 'Bia Lima');
  });

  test('given a member added, promoted and removed '
      'when their history is read '
      'then each step is there, and their person stays', () async {
    await datasource.insertMember(
      workspaceId,
      userId: workerId,
      role: MemberRoleEnum.worker,
      personName: 'Bia',
      changedByUserId: ownerId,
    );
    await datasource.updateRole(
      workspaceId,
      userId: workerId,
      role: MemberRoleEnum.admin,
      changedByUserId: ownerId,
    );
    await datasource.deleteMember(
      workspaceId,
      userId: workerId,
      changedByUserId: ownerId,
    );

    final changeRows = await database.execute(
      Sql.named('''
        select au_change_types.code, au_changes.data ->> 'role'
        from au_changes
        join au_change_types on au_change_types.id = au_changes.change_type_id
        where au_changes.record_id = @userId::uuid
        order by au_changes.changed_at
      '''),
      parameters: {'userId': workerId},
    );
    final personRows = await database.execute(
      "select person_id from br_natural_persons where name = 'Bia'",
    );
    expect(changeRows.map((row) => '${row[0]}:${row[1]}'), [
      'created:worker',
      'updated:admin',
      'deleted:admin',
    ]);
    expect(personRows, hasLength(1));
  });
}
