import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/stock_movement_entity.dart';
import '../../domain/dto/params/stock_movement_params.dart';
import '../dto/models/stock_movement_model.dart';

/// A movement is its own record of who and when, so it keeps no copy in
/// `au_changes`.
class PostgresStockMovementDatasource {
  const PostgresStockMovementDatasource(this.database);

  final Pool<void> database;

  Future<List<StockMovementEntity>> findByItem(
    String workspaceId,
    String catalogItemId,
  ) {
    return select(workspaceId, catalogItemId: catalogItemId);
  }

  /// Every product's movements, the newest first.
  Future<List<StockMovementEntity>> findByWorkspace(String workspaceId) {
    return select(workspaceId);
  }

  /// Every movement of the workspace, of [catalogItemId] when it is given,
  /// or only [movementId] when that is given.
  Future<List<StockMovementModel>> select(
    String workspaceId, {
    String catalogItemId = '',
    String movementId = '',
  }) async {
    final rows = await database.execute(
      Sql.named('''
        select
          ctl_stock_movements.id,
          ctl_stock_movements.item_id,
          ctl_movement_directions.code as direction,
          ctl_stock_movements.quantity,
          ctl_stock_movements.reason,
          ctl_stock_movements.created_at,
          ac_users.email as created_by_email,
          ctl_items.name as item_name
        from ctl_stock_movements
        join ctl_items on ctl_items.id = ctl_stock_movements.item_id
        join ctl_movement_directions
          on ctl_movement_directions.id = ctl_stock_movements.direction_id
        left join ac_users on ac_users.id = ctl_stock_movements.created_by_user_id
        where ctl_stock_movements.workspace_id = @workspaceId::uuid
          and (
            @catalogItemId = ''
            or ctl_stock_movements.item_id::text = @catalogItemId
          )
          and (@movementId = '' or ctl_stock_movements.id::text = @movementId)
        order by ctl_stock_movements.created_at desc, ctl_stock_movements.id
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'catalogItemId': catalogItemId,
        'movementId': movementId,
      },
    );

    return rows
        .map((row) => StockMovementModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  /// [params] must be valid: its direction and quantity are not checked here.
  Future<StockMovementEntity> insert(
    String workspaceId,
    String catalogItemId,
    StockMovementParams params, {
    required String createdByUserId,
  }) async {
    final rows = await database.execute(
      Sql.named('''
        insert into ctl_stock_movements (
          workspace_id, item_id, direction_id, quantity, reason,
          created_by_user_id
        )
        values (
          @workspaceId::uuid,
          @catalogItemId::uuid,
          (select id from ctl_movement_directions where code = @direction),
          @quantity,
          @reason,
          @createdByUserId::uuid
        )
        returning id
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'catalogItemId': catalogItemId,
        'direction': params.direction?.name,
        'quantity': params.quantity,
        'reason': params.reason,
        'createdByUserId': createdByUserId,
      },
    );
    final movementId = rows.single.toColumnMap()['id'].toString();

    return (await select(
      workspaceId,
      catalogItemId: catalogItemId,
      movementId: movementId,
    )).single;
  }
}
