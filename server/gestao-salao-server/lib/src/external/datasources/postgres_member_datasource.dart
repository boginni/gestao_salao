import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/firebase_account_entity.dart';
import '../../domain/dto/entities/member_entity.dart';
import '../../domain/dto/entities/member_role_enum.dart';
import '../dto/models/member_model.dart';

class PostgresMemberDatasource {
  const PostgresMemberDatasource(this.database);

  final Session database;

  /// Compares the ids as text, so an id that isn't a uuid finds nothing
  /// instead of failing.
  Future<MemberRoleEnum?> findRole(String workspaceId, String userId) async {
    final rows = await database.execute(
      Sql.named('''
        select role from workspace_members
        where workspace_id::text = @workspaceId and user_id::text = @userId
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
        select workspace_members.user_id, users.email, workspace_members.role
        from workspace_members
        join users on users.id = workspace_members.user_id
        where workspace_members.workspace_id = @workspaceId::uuid
        order by workspace_members.created_at
      '''),
      parameters: {'workspaceId': workspaceId},
    );

    return rows
        .map((row) => MemberModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  Future<String?> findUserIdByEmail(String email) async {
    final rows = await database.execute(
      Sql.named('select id from users where lower(email) = lower(@email)'),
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
        insert into users (firebase_uid, email)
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

  /// Gives `null` when the user is already a member.
  Future<MemberEntity?> insertMember(
    String workspaceId, {
    required String userId,
    required MemberRoleEnum role,
  }) async {
    final rows = await database.execute(
      Sql.named('''
        with inserted as (
          insert into workspace_members (workspace_id, user_id, role)
          values (@workspaceId::uuid, @userId::uuid, @role)
          on conflict (workspace_id, user_id) do nothing
          returning user_id, role
        )
        select inserted.user_id, users.email, inserted.role
        from inserted
        join users on users.id = inserted.user_id
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'userId': userId,
        'role': role.name,
      },
    );

    if (rows.isEmpty) {
      return null;
    }

    return MemberModel.fromColumns(rows.single.toColumnMap());
  }

  Future<MemberEntity> updateRole(
    String workspaceId, {
    required String userId,
    required MemberRoleEnum role,
  }) async {
    final rows = await database.execute(
      Sql.named('''
        with updated as (
          update workspace_members set role = @role
          where workspace_id = @workspaceId::uuid and user_id = @userId::uuid
          returning user_id, role
        )
        select updated.user_id, users.email, updated.role
        from updated
        join users on users.id = updated.user_id
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'userId': userId,
        'role': role.name,
      },
    );

    return MemberModel.fromColumns(rows.single.toColumnMap());
  }

  Future<void> deleteMember(
    String workspaceId, {
    required String userId,
  }) async {
    await database.execute(
      Sql.named('''
        delete from workspace_members
        where workspace_id = @workspaceId::uuid and user_id = @userId::uuid
      '''),
      parameters: {'workspaceId': workspaceId, 'userId': userId},
    );
  }
}
