import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/change_record_type_enum.dart';
import '../../domain/dto/entities/change_type_enum.dart';
import '../../domain/dto/entities/member_role_enum.dart';
import '../../domain/dto/entities/workspace_entity.dart';
import '../../domain/dto/params/create_workspace_params.dart';
import '../../domain/dto/params/update_workspace_params.dart';
import '../dto/models/workspace_model.dart';
import 'postgres_change_datasource.dart';
import 'postgres_member_datasource.dart';

class PostgresWorkspaceDatasource {
  const PostgresWorkspaceDatasource(
    this.database,
    this.members,
    this.changes, {
    this.defaultPriceTableName = 'Tabela padrão',
    this.tablesOwnedInDeletionOrder = const [
      'au_changes',
      'sys_alerts',
      'sys_data_removal_requests',
      'sys_workspace_settings',
      'fn_records',
      'sc_bookings',
      'sc_session_n_items',
      'sc_session_n_files',
      'sc_sessions',
      'br_client_n_files',
      'ctl_item_n_files',
      'ctl_stock_movements',
      'ctl_items',
      'ctl_price_tables',
      'sys_files',
      'ws_locations',
      'ac_workspace_n_users',
      'br_persons',
    ],
  });

  final Pool<void> database;

  final PostgresMemberDatasource members;

  final PostgresChangeDatasource changes;

  /// REFACTOR: comes from the app's language once the app shows price tables.
  final String defaultPriceTableName;

  /// Every table with a workspace_id, children before parents. Persons go
  /// after the memberships and locations that point at them; their contacts,
  /// addresses and roles go with them.
  final List<String> tablesOwnedInDeletionOrder;

  Future<List<WorkspaceEntity>> findByMember(String userId) async {
    final rows = await database.execute(
      Sql.named('''
        select ws_workspaces.id, ws_workspaces.name, ws_workspaces.address
        from ac_workspace_n_users
        join ws_workspaces on ws_workspaces.id = ac_workspace_n_users.workspace_id
        where ac_workspace_n_users.user_id = @userId::uuid
        order by ws_workspaces.name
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
          insert into ws_workspaces (name, address)
          values (@name, @address)
          returning id, name, address
        '''),
        parameters: {'name': params.name, 'address': params.address},
      );

      final workspace = WorkspaceModel.fromColumns(
        workspaceRows.single.toColumnMap(),
      );

      await changes.append(
        transaction,
        workspaceId: workspace.id,
        recordType: ChangeRecordTypeEnum.workspace,
        recordId: workspace.id,
        changeType: ChangeTypeEnum.created,
        changedByUserId: ownerUserId,
        recordData: workspace.toChangeData(),
      );

      final ownerRows = await transaction.execute(
        Sql.named('select email from ac_users where id = @userId::uuid'),
        parameters: {'userId': ownerUserId},
      );

      await members.insertMembership(
        transaction,
        workspaceId: workspace.id,
        userId: ownerUserId,
        role: MemberRoleEnum.owner,
        personName: ownerRows.single.first! as String,
        changedByUserId: ownerUserId,
      );

      await transaction.execute(
        Sql.named('''
          insert into sys_workspace_settings (workspace_id, updated_by_user_id)
          values (@workspaceId::uuid, @userId::uuid)
        '''),
        parameters: {'workspaceId': workspace.id, 'userId': ownerUserId},
      );

      await transaction.execute(
        Sql.named('''
          insert into ctl_price_tables (workspace_id, name, is_default)
          values (@workspaceId::uuid, @name, true)
        '''),
        parameters: {
          'workspaceId': workspace.id,
          'name': defaultPriceTableName,
        },
      );

      return workspace;
    });
  }

  Future<WorkspaceEntity> update(
    String workspaceId,
    UpdateWorkspaceParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          update ws_workspaces set name = @name, address = @address
          where id = @workspaceId::uuid
          returning id, name, address
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'name': params.name,
          'address': params.address,
        },
      );
      final workspace = WorkspaceModel.fromColumns(rows.single.toColumnMap());

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.workspace,
        recordId: workspaceId,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
        recordData: workspace.toChangeData(),
      );

      return workspace;
    });
  }

  /// Removes everything the workspace owns, its audit history included, in an
  /// order that respects the foreign keys.
  Future<void> delete(String workspaceId) {
    return database.runTx((transaction) async {
      await transaction.execute(
        Sql.named(
          "select set_config('app.deleting_workspace_id', @workspaceId, true)",
        ),
        parameters: {'workspaceId': workspaceId},
      );

      for (final tableName in tablesOwnedInDeletionOrder) {
        await transaction.execute(
          Sql.named(
            'delete from $tableName where workspace_id = @workspaceId::uuid',
          ),
          parameters: {'workspaceId': workspaceId},
        );
      }

      await transaction.execute(
        Sql.named('delete from ws_workspaces where id = @workspaceId::uuid'),
        parameters: {'workspaceId': workspaceId},
      );
    });
  }
}
