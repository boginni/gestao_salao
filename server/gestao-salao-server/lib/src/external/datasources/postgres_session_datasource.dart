import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/change_record_type_enum.dart';
import '../../domain/dto/entities/change_type_enum.dart';
import '../../domain/dto/entities/session_state_enum.dart';
import '../../domain/dto/params/session_item_params.dart';
import '../../domain/dto/params/session_params.dart';
import '../dto/models/session_item_model.dart';
import '../dto/models/session_model.dart';
import 'postgres_change_datasource.dart';

/// Every save appends the whole session to `au_changes`, in its transaction.
class PostgresSessionDatasource {
  const PostgresSessionDatasource(this.database, this.changes);

  final Pool<void> database;

  final PostgresChangeDatasource changes;

  Future<List<SessionModel>> findByClient(String workspaceId, String clientId) {
    return select(database, workspaceId, clientId: clientId);
  }

  Future<SessionModel?> findById(String workspaceId, String sessionId) async {
    final sessions = await select(database, workspaceId, sessionId: sessionId);

    return sessions.isEmpty ? null : sessions.single;
  }

  Future<bool> hasClient(String workspaceId, String clientId) async {
    final rows = await database.execute(
      Sql.named('''
        select 1 from br_clients
        where workspace_id = @workspaceId::uuid and person_id::text = @clientId
      '''),
      parameters: {'workspaceId': workspaceId, 'clientId': clientId},
    );

    return rows.isNotEmpty;
  }

  /// The newest first, each with its items in order.
  Future<List<SessionModel>> select(
    Session session,
    String workspaceId, {
    String clientId = '',
    String sessionId = '',
  }) async {
    final sessionRows = await session.execute(
      Sql.named('''
        select
          sc_sessions.id, sc_sessions.client_person_id,
          br_natural_persons.name as client_name,
          sc_session_states.code as state, sc_sessions.observations,
          sc_sessions.started_at, sc_sessions.finished_at,
          sc_sessions.created_at, ac_users.email as created_by_email
        from sc_sessions
        join sc_session_states on sc_session_states.id = sc_sessions.state_id
        join br_natural_persons
          on br_natural_persons.person_id = sc_sessions.client_person_id
        left join ac_users on ac_users.id = sc_sessions.created_by_user_id
        where sc_sessions.workspace_id = @workspaceId::uuid
          and (@clientId = '' or sc_sessions.client_person_id::text = @clientId)
          and (@sessionId = '' or sc_sessions.id::text = @sessionId)
        order by sc_sessions.created_at desc, sc_sessions.id
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'clientId': clientId,
        'sessionId': sessionId,
      },
    );
    final itemRows = await session.execute(
      Sql.named('''
        select
          sc_session_n_items.session_id, sc_session_n_items.id,
          sc_session_n_items.item_id, sc_session_n_items.name,
          sc_session_n_items.quantity_used,
          sc_session_n_items.stock_movement_id,
          sc_session_n_items.observations,
          ctl_measure_types.code as measure
        from sc_session_n_items
        join sc_sessions on sc_sessions.id = sc_session_n_items.session_id
        left join ctl_items on ctl_items.id = sc_session_n_items.item_id
        left join ctl_measure_types
          on ctl_measure_types.id = ctl_items.measure_type_id
        where sc_session_n_items.workspace_id = @workspaceId::uuid
          and (@clientId = '' or sc_sessions.client_person_id::text = @clientId)
          and (@sessionId = '' or sc_sessions.id::text = @sessionId)
        order by sc_session_n_items.position, sc_session_n_items.created_at
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'clientId': clientId,
        'sessionId': sessionId,
      },
    );
    final itemsBySessionId = <String, List<SessionItemModel>>{};

    for (final itemRow in itemRows) {
      final columns = itemRow.toColumnMap();
      final itemSessionId = columns['session_id'].toString();

      itemsBySessionId
          .putIfAbsent(itemSessionId, () => [])
          .add(SessionItemModel.fromColumns(columns));
    }

    return [
      for (final sessionRow in sessionRows)
        SessionModel.fromColumns(
          sessionRow.toColumnMap(),
          itemsBySessionId[sessionRow.toColumnMap()['id'].toString()] ?? [],
        ),
    ];
  }

  Future<SessionModel> insert(
    String workspaceId,
    String clientId,
    SessionParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          insert into sc_sessions (
            workspace_id, client_person_id, state_id, observations,
            started_at, finished_at, created_by_user_id
          )
          values (
            @workspaceId::uuid, @clientId::uuid,
            (select id from sc_session_states where code = @state),
            @observations,
            case when @state in ('ongoing', 'completed') then now() end,
            case when @state in ('completed', 'cancelled') then now() end,
            @userId::uuid
          )
          returning id::text
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'clientId': clientId,
          'state': (params.state ?? SessionStateEnum.ongoing).name,
          'observations': params.observations,
          'userId': changedByUserId,
        },
      );
      final sessionId = rows.single.single! as String;

      return appendChange(
        transaction,
        workspaceId,
        sessionId,
        changeType: ChangeTypeEnum.created,
        changedByUserId: changedByUserId,
      );
    });
  }

  /// The start is kept once set; the end is set on completion or
  /// cancellation and cleared when the session is reopened.
  Future<SessionModel?> update(
    String workspaceId,
    String sessionId,
    SessionParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          update sc_sessions set
            state_id = (select id from sc_session_states where code = @state),
            observations = @observations,
            started_at = coalesce(
              started_at,
              case when @state in ('ongoing', 'completed') then now() end
            ),
            finished_at = case
              when @state in ('completed', 'cancelled')
                then coalesce(finished_at, now())
            end,
            updated_at = now()
          where workspace_id = @workspaceId::uuid and id::text = @sessionId
          returning id
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'sessionId': sessionId,
          'state': (params.state ?? SessionStateEnum.ongoing).name,
          'observations': params.observations,
        },
      );

      if (rows.isEmpty) {
        return null;
      }

      return appendChange(
        transaction,
        workspaceId,
        sessionId,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
      );
    });
  }

  /// The catalog item and name come checked from the repository, which
  /// copies the item's own name. Taking from stock records the movement in
  /// the same transaction.
  Future<SessionModel?> insertItem(
    String workspaceId,
    String sessionId,
    SessionItemParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final sessions = await select(
        transaction,
        workspaceId,
        sessionId: sessionId,
      );

      if (sessions.isEmpty) {
        return null;
      }

      String? stockMovementId;

      if (params.isTakenFromStock) {
        final movementRows = await transaction.execute(
          Sql.named('''
            insert into ctl_stock_movements (
              workspace_id, item_id, direction_id, quantity, reason,
              created_by_user_id
            )
            values (
              @workspaceId::uuid, @itemId::uuid,
              (select id from ctl_movement_directions where code = 'outgoing'),
              @quantity, @reason, @userId::uuid
            )
            returning id::text
          '''),
          parameters: {
            'workspaceId': workspaceId,
            'itemId': params.catalogItemId,
            'quantity': params.quantityUsed,
            'reason': sessions.single.clientName,
            'userId': changedByUserId,
          },
        );

        stockMovementId = movementRows.single.single! as String;
      }

      await transaction.execute(
        Sql.named('''
          insert into sc_session_n_items (
            session_id, workspace_id, item_id, name, quantity_used,
            stock_movement_id, observations, position
          )
          select
            @sessionId::uuid, @workspaceId::uuid, @itemId::uuid, @name,
            @quantity, @stockMovementId::uuid, @observations,
            coalesce(max(position) + 1, 0)
          from sc_session_n_items where session_id = @sessionId::uuid
        '''),
        parameters: {
          'sessionId': sessionId,
          'workspaceId': workspaceId,
          'itemId': params.catalogItemId.isEmpty ? null : params.catalogItemId,
          'name': params.name,
          'quantity': params.quantityUsed,
          'stockMovementId': stockMovementId,
          'observations': params.observations,
        },
      );

      return appendChange(
        transaction,
        workspaceId,
        sessionId,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
      );
    });
  }

  Future<SessionModel?> deleteItem(
    String workspaceId,
    String sessionId,
    String sessionItemId, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          delete from sc_session_n_items
          where workspace_id = @workspaceId::uuid
            and session_id::text = @sessionId and id::text = @sessionItemId
          returning id
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'sessionId': sessionId,
          'sessionItemId': sessionItemId,
        },
      );

      if (rows.isEmpty) {
        return null;
      }

      return appendChange(
        transaction,
        workspaceId,
        sessionId,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
      );
    });
  }

  Future<SessionModel> appendChange(
    Session transaction,
    String workspaceId,
    String sessionId, {
    required ChangeTypeEnum changeType,
    required String changedByUserId,
  }) async {
    final sessions = await select(
      transaction,
      workspaceId,
      sessionId: sessionId,
    );
    final savedSession = sessions.single;

    await changes.append(
      transaction,
      workspaceId: workspaceId,
      recordType: ChangeRecordTypeEnum.session,
      recordId: sessionId,
      changeType: changeType,
      changedByUserId: changedByUserId,
      recordData: savedSession.toChangeData(),
    );

    return savedSession;
  }
}
