import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/change_record_type_enum.dart';
import '../../domain/dto/entities/change_type_enum.dart';
import '../../domain/dto/entities/item_price_entity.dart';
import '../../domain/dto/entities/price_table_entity.dart';
import '../dto/models/item_price_model.dart';
import '../dto/models/price_table_model.dart';
import 'postgres_change_datasource.dart';

/// Every change keeps a full copy of the table, its prices included.
class PostgresPriceTableDatasource {
  const PostgresPriceTableDatasource(this.database, this.changes);

  final Pool<void> database;

  final PostgresChangeDatasource changes;

  Future<List<PriceTableEntity>> findByWorkspace(String workspaceId) async {
    final rows = await database.execute(
      Sql.named('''
        select id, name, is_default from ctl_price_tables
        where workspace_id = @workspaceId::uuid
        order by is_default desc, name
      '''),
      parameters: {'workspaceId': workspaceId},
    );

    return rows
        .map((row) => PriceTableModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  Future<bool> exists(String workspaceId, String priceTableId) async {
    final rows = await database.execute(
      Sql.named('''
        select 1 from ctl_price_tables
        where workspace_id = @workspaceId::uuid and id::text = @priceTableId
      '''),
      parameters: {'workspaceId': workspaceId, 'priceTableId': priceTableId},
    );

    return rows.isNotEmpty;
  }

  /// Starts with the default table's prices, so no item is left without one.
  Future<PriceTableEntity> insert(
    String workspaceId,
    String name, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          insert into ctl_price_tables (workspace_id, name)
          values (@workspaceId::uuid, @name)
          returning id, name, is_default
        '''),
        parameters: {'workspaceId': workspaceId, 'name': name},
      );
      final priceTable = PriceTableModel.fromColumns(rows.single.toColumnMap());

      await transaction.execute(
        Sql.named('''
          insert into ctl_price_table_n_items (
            price_table_id, item_id, workspace_id, price_cents
          )
          select @priceTableId::uuid, item_id, workspace_id, price_cents
          from ctl_price_table_n_items
          where price_table_id = (
            select id from ctl_price_tables
            where workspace_id = @workspaceId::uuid and is_default
          )
        '''),
        parameters: {'priceTableId': priceTable.id, 'workspaceId': workspaceId},
      );

      await appendChange(
        transaction,
        workspaceId,
        priceTable.id,
        changeType: ChangeTypeEnum.created,
        changedByUserId: changedByUserId,
      );

      return priceTable;
    });
  }

  /// Null when the workspace has no such table.
  Future<PriceTableEntity?> rename(
    String workspaceId,
    String priceTableId,
    String name, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          update ctl_price_tables set name = @name, updated_at = now()
          where workspace_id = @workspaceId::uuid and id::text = @priceTableId
          returning id, name, is_default
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'priceTableId': priceTableId,
          'name': name,
        },
      );

      if (rows.isEmpty) {
        return null;
      }

      await appendChange(
        transaction,
        workspaceId,
        priceTableId,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
      );

      return PriceTableModel.fromColumns(rows.single.toColumnMap());
    });
  }

  Future<List<ItemPriceEntity>> findPrices(
    String workspaceId,
    String priceTableId,
  ) async {
    final rows = await database.execute(
      Sql.named('''
        select item_id, price_cents from ctl_price_table_n_items
        where workspace_id = @workspaceId::uuid
          and price_table_id::text = @priceTableId
        order by item_id
      '''),
      parameters: {'workspaceId': workspaceId, 'priceTableId': priceTableId},
    );

    return rows
        .map((row) => ItemPriceModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  /// Null when the table or the item isn't in the workspace.
  Future<ItemPriceEntity?> setPrice(
    String workspaceId,
    String priceTableId,
    String catalogItemId,
    int priceCents, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          insert into ctl_price_table_n_items (
            price_table_id, item_id, workspace_id, price_cents
          )
          select ctl_price_tables.id, ctl_items.id, @workspaceId::uuid, @priceCents
          from ctl_price_tables, ctl_items
          where ctl_price_tables.workspace_id = @workspaceId::uuid
            and ctl_price_tables.id::text = @priceTableId
            and ctl_items.workspace_id = @workspaceId::uuid
            and ctl_items.id::text = @catalogItemId
          on conflict (price_table_id, item_id) do update set
            price_cents = excluded.price_cents,
            updated_at = now()
          returning item_id, price_cents
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'priceTableId': priceTableId,
          'catalogItemId': catalogItemId,
          'priceCents': priceCents,
        },
      );

      if (rows.isEmpty) {
        return null;
      }

      await appendChange(
        transaction,
        workspaceId,
        priceTableId,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
      );

      return ItemPriceModel.fromColumns(rows.single.toColumnMap());
    });
  }

  /// Copies the table as it is now in [session]: name, whether it's the
  /// default, and every price by item id.
  Future<void> appendChange(
    Session session,
    String workspaceId,
    String priceTableId, {
    required ChangeTypeEnum changeType,
    required String changedByUserId,
  }) async {
    final rows = await session.execute(
      Sql.named('''
        select
          ctl_price_tables.name,
          ctl_price_tables.is_default,
          coalesce(
            jsonb_object_agg(
              ctl_price_table_n_items.item_id,
              ctl_price_table_n_items.price_cents
            ) filter (where ctl_price_table_n_items.item_id is not null),
            '{}'
          ) as prices
        from ctl_price_tables
        left join ctl_price_table_n_items
          on ctl_price_table_n_items.price_table_id = ctl_price_tables.id
        where ctl_price_tables.id = @priceTableId::uuid
        group by ctl_price_tables.id
      '''),
      parameters: {'priceTableId': priceTableId},
    );
    final columns = rows.single.toColumnMap();

    await changes.append(
      session,
      workspaceId: workspaceId,
      recordType: ChangeRecordTypeEnum.priceTable,
      recordId: priceTableId,
      changeType: changeType,
      changedByUserId: changedByUserId,
      recordData: {
        'name': columns['name'],
        'isDefault': columns['is_default'],
        'pricesCentsByItemId': columns['prices'],
      },
    );
  }
}
