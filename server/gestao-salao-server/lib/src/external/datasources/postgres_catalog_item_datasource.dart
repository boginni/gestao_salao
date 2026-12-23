import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/catalog_item_entity.dart';
import '../../domain/dto/entities/change_record_type_enum.dart';
import '../../domain/dto/entities/change_type_enum.dart';
import '../../domain/dto/params/catalog_item_params.dart';
import '../dto/models/catalog_item_model.dart';
import 'postgres_change_datasource.dart';

/// An item's price is its price in the workspace's default price table.
///
/// REFACTOR: other price tables exist in the schema, but nothing reads or
/// writes them yet.
class PostgresCatalogItemDatasource {
  const PostgresCatalogItemDatasource(this.database, this.changes);

  final Pool<void> database;

  final PostgresChangeDatasource changes;

  Future<List<CatalogItemEntity>> findByWorkspace(String workspaceId) {
    return select(database, workspaceId);
  }

  Future<CatalogItemEntity?> findById(
    String workspaceId,
    String catalogItemId,
  ) async {
    final catalogItems = await select(
      database,
      workspaceId,
      catalogItemId: catalogItemId,
    );

    return catalogItems.firstOrNull;
  }

  /// Every item of the workspace, or only [catalogItemId] when it is given.
  Future<List<CatalogItemModel>> select(
    Session session,
    String workspaceId, {
    String catalogItemId = '',
  }) async {
    final rows = await session.execute(
      Sql.named('''
        select
          ctl_items.id,
          ctl_item_types.code as kind,
          ctl_items.name,
          ctl_items.description,
          ctl_items.content_amount,
          ctl_measure_types.code as measure,
          ctl_price_table_n_items.price_cents
        from ctl_items
        join ctl_item_types on ctl_item_types.id = ctl_items.item_type_id
        join ctl_measure_types
          on ctl_measure_types.id = ctl_items.measure_type_id
        join ctl_price_tables
          on ctl_price_tables.workspace_id = ctl_items.workspace_id
          and ctl_price_tables.is_default
        join ctl_price_table_n_items
          on ctl_price_table_n_items.price_table_id = ctl_price_tables.id
          and ctl_price_table_n_items.item_id = ctl_items.id
        where ctl_items.workspace_id = @workspaceId::uuid
          and (@catalogItemId = '' or ctl_items.id::text = @catalogItemId)
        order by ctl_items.item_type_id, ctl_items.name
      '''),
      parameters: {'workspaceId': workspaceId, 'catalogItemId': catalogItemId},
    );

    return rows
        .map((row) => CatalogItemModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  /// One transaction, so the item, its default price and its change are
  /// saved together or not at all.
  Future<CatalogItemEntity> insert(
    String workspaceId,
    CatalogItemParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final itemRows = await transaction.execute(
        Sql.named('''
          insert into ctl_items (
            workspace_id, item_type_id, name, description, measure_type_id,
            content_amount
          )
          values (
            @workspaceId::uuid,
            (select id from ctl_item_types where code = @kind),
            @name,
            @description,
            (select id from ctl_measure_types where code = @measure),
            @contentAmount
          )
          returning id
        '''),
        parameters: {'workspaceId': workspaceId, ...itemValuesOf(params)},
      );
      final catalogItemId = itemRows.single.toColumnMap()['id'].toString();

      await savePrice(
        transaction,
        workspaceId,
        catalogItemId,
        params.priceCents,
      );

      final catalogItem = (await select(
        transaction,
        workspaceId,
        catalogItemId: catalogItemId,
      )).single;

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.item,
        recordId: catalogItem.id,
        changeType: ChangeTypeEnum.created,
        changedByUserId: changedByUserId,
        recordData: catalogItem.toChangeData(),
      );

      return catalogItem;
    });
  }

  /// Null when the workspace has no such item.
  Future<CatalogItemEntity?> update(
    String workspaceId,
    String catalogItemId,
    CatalogItemParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final itemRows = await transaction.execute(
        Sql.named('''
          update ctl_items set
            item_type_id = (select id from ctl_item_types where code = @kind),
            name = @name,
            description = @description,
            measure_type_id =
              (select id from ctl_measure_types where code = @measure),
            content_amount = @contentAmount,
            updated_at = now()
          where workspace_id = @workspaceId::uuid
            and id::text = @catalogItemId
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'catalogItemId': catalogItemId,
          ...itemValuesOf(params),
        },
      );

      if (itemRows.affectedRows == 0) {
        return null;
      }

      await savePrice(
        transaction,
        workspaceId,
        catalogItemId,
        params.priceCents,
      );

      final catalogItem = (await select(
        transaction,
        workspaceId,
        catalogItemId: catalogItemId,
      )).single;

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.item,
        recordId: catalogItem.id,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
        recordData: catalogItem.toChangeData(),
      );

      return catalogItem;
    });
  }

  /// Whether the workspace had such an item. Its prices go with it.
  Future<bool> delete(
    String workspaceId,
    String catalogItemId, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final catalogItems = await select(
        transaction,
        workspaceId,
        catalogItemId: catalogItemId,
      );

      if (catalogItems.isEmpty) {
        return false;
      }

      await transaction.execute(
        Sql.named('''
          delete from ctl_items
          where workspace_id = @workspaceId::uuid and id::text = @catalogItemId
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'catalogItemId': catalogItemId,
        },
      );

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.item,
        recordId: catalogItemId,
        changeType: ChangeTypeEnum.deleted,
        changedByUserId: changedByUserId,
        recordData: catalogItems.single.toChangeData(),
      );

      return true;
    });
  }

  /// Sets the item's price in the default price table. With no default
  /// table the price table id is null, so the save fails instead of leaving
  /// the item without a price.
  Future<void> savePrice(
    Session session,
    String workspaceId,
    String catalogItemId,
    int? priceCents,
  ) async {
    await session.execute(
      Sql.named('''
        insert into ctl_price_table_n_items (
          price_table_id, item_id, workspace_id, price_cents
        )
        values (
          (
            select id from ctl_price_tables
            where workspace_id = @workspaceId::uuid and is_default
          ),
          @catalogItemId::uuid,
          @workspaceId::uuid,
          @priceCents
        )
        on conflict (price_table_id, item_id) do update set
          price_cents = excluded.price_cents,
          updated_at = now()
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'catalogItemId': catalogItemId,
        'priceCents': priceCents,
      },
    );
  }

  Map<String, Object?> itemValuesOf(CatalogItemParams params) {
    return {
      'kind': params.kind?.name,
      'name': params.name,
      'description': params.description,
      'measure': params.measure.name,
      'contentAmount': params.contentAmount,
    };
  }
}
