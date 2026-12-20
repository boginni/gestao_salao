import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/workspace_entity.dart';
import '../../domain/dto/params/create_workspace_params.dart';
import '../../domain/dto/params/update_workspace_params.dart';
import '../dto/models/workspace_model.dart';

class PostgresWorkspaceDatasource {
  const PostgresWorkspaceDatasource(this.database);

  final Pool<void> database;

  Future<List<WorkspaceEntity>> findByMember(String userId) async {
    final rows = await database.execute(
      Sql.named('''
        select workspaces.id, workspaces.name, workspaces.address
        from workspace_members
        join workspaces on workspaces.id = workspace_members.workspace_id
        where workspace_members.user_id = @userId::uuid
        order by workspaces.name
      '''),
      parameters: {'userId': userId},
    );

    return rows
        .map((row) => WorkspaceModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  Future<WorkspaceEntity> createWithOwner(
    CreateWorkspaceParams params, {
    required String ownerUserId,
  }) {
    return database.runTx((transaction) async {
      final workspaceRows = await transaction.execute(
        Sql.named('''
          insert into workspaces (name, address)
          values (@name, @address)
          returning id, name, address
        '''),
        parameters: {'name': params.name, 'address': params.address},
      );

      final workspace = WorkspaceModel.fromColumns(
        workspaceRows.single.toColumnMap(),
      );

      await transaction.execute(
        Sql.named('''
          insert into workspace_members (workspace_id, user_id, role)
          values (@workspaceId::uuid, @userId::uuid, 'owner')
        '''),
        parameters: {'workspaceId': workspace.id, 'userId': ownerUserId},
      );

      return workspace;
    });
  }

  Future<WorkspaceEntity> update(
    String workspaceId,
    UpdateWorkspaceParams params,
  ) async {
    final rows = await database.execute(
      Sql.named('''
        update workspaces set name = @name, address = @address
        where id = @workspaceId::uuid
        returning id, name, address
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'name': params.name,
        'address': params.address,
      },
    );

    return WorkspaceModel.fromColumns(rows.single.toColumnMap());
  }

  Future<void> delete(String workspaceId) {
    return database.runTx((transaction) async {
      await transaction.execute(
        Sql.named(
          'delete from locations where workspace_id = @workspaceId::uuid',
        ),
        parameters: {'workspaceId': workspaceId},
      );

      await transaction.execute(
        Sql.named(
          'delete from legal_entities where workspace_id = @workspaceId::uuid',
        ),
        parameters: {'workspaceId': workspaceId},
      );

      await transaction.execute(
        Sql.named(
          'delete from workspace_members where workspace_id = @workspaceId::uuid',
        ),
        parameters: {'workspaceId': workspaceId},
      );

      await transaction.execute(
        Sql.named('delete from workspaces where id = @workspaceId::uuid'),
        parameters: {'workspaceId': workspaceId},
      );
    });
  }
}
