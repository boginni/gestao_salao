import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/change_record_type_enum.dart';
import '../../domain/dto/entities/change_type_enum.dart';
import '../../domain/dto/entities/firebase_account_entity.dart';
import '../../domain/dto/entities/member_entity.dart';
import '../../domain/dto/entities/member_role_enum.dart';
import '../dto/models/member_model.dart';
import 'postgres_change_datasource.dart';

class PostgresMemberDatasource {
  const PostgresMemberDatasource(this.database, this.changes);

  final Pool<void> database;

  final PostgresChangeDatasource changes;

  /// Compares the ids as text, so an id that isn't a uuid finds nothing
  /// instead of failing.
  Future<MemberRoleEnum?> findRole(String workspaceId, String userId) async {
    final rows = await database.execute(
      Sql.named('''
        select ac_member_roles.code as role
        from ac_workspace_n_users
        join ac_member_roles on ac_member_roles.id = ac_workspace_n_users.role_id
        where ac_workspace_n_users.workspace_id::text = @workspaceId
          and ac_workspace_n_users.user_id::text = @userId
      '''),
      parameters: {'workspaceId': workspaceId, 'userId': userId},
    );

    if (rows.isEmpty) {
      return null;
    }

    return MemberRoleEnum.values.byName(rows.single.first! as String);
  }

  Future<bool> canManageMembers(
    String workspaceId, {
    required String userId,
  }) async {
    final role = await findRole(workspaceId, userId);

    return role?.canManageMembers ?? false;
  }

  Future<List<MemberEntity>> findByWorkspace(String workspaceId) async {
    final rows = await database.execute(
      Sql.named('''
        select
          ac_workspace_n_users.user_id, ac_users.email,
          ac_member_roles.code as role
        from ac_workspace_n_users
        join ac_users on ac_users.id = ac_workspace_n_users.user_id
        join ac_member_roles on ac_member_roles.id = ac_workspace_n_users.role_id
        where ac_workspace_n_users.workspace_id = @workspaceId::uuid
        order by ac_workspace_n_users.created_at
      '''),
      parameters: {'workspaceId': workspaceId},
    );

    return rows
        .map((row) => MemberModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  Future<String?> findUserIdByEmail(String email) async {
    final rows = await database.execute(
      Sql.named('select id from ac_users where lower(email) = lower(@email)'),
      parameters: {'email': email},
    );

    if (rows.isEmpty) {
      return null;
    }

    return rows.first.first.toString();
  }

  /// Saves a person who has a Firebase account but hasn't signed in here yet.
  Future<String> saveKnownUser(FirebaseAccountEntity account) async {
    final rows = await database.execute(
      Sql.named('''
        insert into ac_users (firebase_uid, email)
        values (@firebaseUid, @email)
        on conflict (firebase_uid) do update set email = excluded.email
        returning id
      '''),
      parameters: {
        'firebaseUid': account.firebaseUid,
        'email': account.email,
      },
    );

    return rows.single.first.toString();
  }

  /// Gives `null` when the user is already a member. One transaction, so the
  /// member's person, the membership and its change are saved together.
  Future<MemberEntity?> insertMember(
    String workspaceId, {
    required String userId,
    required MemberRoleEnum role,
    required String personName,
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final existingRows = await transaction.execute(
        Sql.named('''
          select 1 from ac_workspace_n_users
          where workspace_id = @workspaceId::uuid and user_id = @userId::uuid
        '''),
        parameters: {'workspaceId': workspaceId, 'userId': userId},
      );

      if (existingRows.isNotEmpty) {
        return null;
      }

      return insertMembership(
        transaction,
        workspaceId: workspaceId,
        userId: userId,
        role: role,
        personName: personName,
        changedByUserId: changedByUserId,
      );
    });
  }

  /// Saves the member's person and the membership in [session], with its
  /// change. Also used when a workspace is created, for its owner.
  Future<MemberEntity> insertMembership(
    Session session, {
    required String workspaceId,
    required String userId,
    required MemberRoleEnum role,
    required String personName,
    required String changedByUserId,
  }) async {
    final rows = await session.execute(
      Sql.named('''
        with new_person as (
          insert into br_persons (workspace_id, person_type_id)
          values (
            @workspaceId::uuid,
            (select id from br_person_types where code = 'natural')
          )
          returning id, workspace_id
        ),
        new_natural_person as (
          insert into br_natural_persons (person_id, workspace_id, name)
          select id, workspace_id, @personName from new_person
          returning person_id, workspace_id
        ),
        new_membership as (
          insert into ac_workspace_n_users (
            workspace_id, user_id, role_id, person_id
          )
          select
            workspace_id,
            @userId::uuid,
            (select id from ac_member_roles where code = @role),
            person_id
          from new_natural_person
          returning user_id, role_id, person_id
        )
        select
          new_membership.user_id,
          new_membership.person_id,
          ac_users.email,
          ac_member_roles.code as role
        from new_membership
        join ac_users on ac_users.id = new_membership.user_id
        join ac_member_roles on ac_member_roles.id = new_membership.role_id
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'userId': userId,
        'role': role.name,
        'personName': personName,
      },
    );
    final columns = rows.single.toColumnMap();
    final member = MemberModel.fromColumns(columns);

    await changes.append(
      session,
      workspaceId: workspaceId,
      recordType: ChangeRecordTypeEnum.member,
      recordId: userId,
      changeType: ChangeTypeEnum.created,
      changedByUserId: changedByUserId,
      recordData: {
        ...member.toChangeData(),
        'personId': columns['person_id'].toString(),
        'personName': personName,
      },
    );

    return member;
  }

  Future<MemberEntity> updateRole(
    String workspaceId, {
    required String userId,
    required MemberRoleEnum role,
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          with updated as (
            update ac_workspace_n_users set
              role_id = (select id from ac_member_roles where code = @role)
            where workspace_id = @workspaceId::uuid
              and user_id = @userId::uuid
            returning user_id, role_id
          )
          select updated.user_id, ac_users.email, ac_member_roles.code as role
          from updated
          join ac_users on ac_users.id = updated.user_id
          join ac_member_roles on ac_member_roles.id = updated.role_id
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'userId': userId,
          'role': role.name,
        },
      );
      final member = MemberModel.fromColumns(rows.single.toColumnMap());

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.member,
        recordId: userId,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
        recordData: member.toChangeData(),
      );

      return member;
    });
  }

  /// The member's person stays: it is the workspace's record of them.
  ///
  /// REFACTOR: decide whether removing a member also removes their person
  /// when they hold no other role.
  Future<void> deleteMember(
    String workspaceId, {
    required String userId,
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          with deleted as (
            delete from ac_workspace_n_users
            where workspace_id = @workspaceId::uuid
              and user_id = @userId::uuid
            returning user_id, role_id
          )
          select deleted.user_id, ac_users.email, ac_member_roles.code as role
          from deleted
          join ac_users on ac_users.id = deleted.user_id
          join ac_member_roles on ac_member_roles.id = deleted.role_id
        '''),
        parameters: {'workspaceId': workspaceId, 'userId': userId},
      );

      if (rows.isEmpty) {
        return;
      }

      final member = MemberModel.fromColumns(rows.single.toColumnMap());

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.member,
        recordId: userId,
        changeType: ChangeTypeEnum.deleted,
        changedByUserId: changedByUserId,
        recordData: member.toChangeData(),
      );
    });
  }
}
