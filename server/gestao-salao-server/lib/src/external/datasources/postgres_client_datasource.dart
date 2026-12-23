import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/change_record_type_enum.dart';
import '../../domain/dto/entities/change_type_enum.dart';
import '../../domain/dto/entities/client_entity.dart';
import '../../domain/dto/params/client_params.dart';
import '../dto/models/client_model.dart';
import 'postgres_change_datasource.dart';

/// A client is a natural person with a client role; its email and phone are
/// two of the person's contacts.
///
/// REFACTOR: a person may have many contacts, but a client still shows one
/// email and one phone: the oldest of each, and saving replaces them all.
class PostgresClientDatasource {
  const PostgresClientDatasource(this.database, this.changes);

  final Pool<void> database;

  final PostgresChangeDatasource changes;

  Future<List<ClientEntity>> findByWorkspace(String workspaceId) {
    return select(database, workspaceId);
  }

  /// Every client of the workspace, or only [clientId] when it is given.
  Future<List<ClientModel>> select(
    Session session,
    String workspaceId, {
    String clientId = '',
  }) async {
    final rows = await session.execute(
      Sql.named('''
        select
          br_natural_persons.person_id as id,
          br_natural_persons.name,
          br_natural_persons.cpf,
          coalesce(email.value, '') as email,
          coalesce(phone.value, '') as phone
        from br_clients
        join br_natural_persons using (person_id, workspace_id)
        cross join (
          select id from br_contact_types where code = 'email'
        ) as email_type
        cross join (
          select id from br_contact_types where code = 'phone'
        ) as phone_type
        left join lateral (
          select value from br_contacts
          where br_contacts.person_id = br_natural_persons.person_id
            and br_contacts.contact_type_id = email_type.id
          order by br_contacts.created_at, br_contacts.id
          limit 1
        ) as email on true
        left join lateral (
          select value from br_contacts
          where br_contacts.person_id = br_natural_persons.person_id
            and br_contacts.contact_type_id = phone_type.id
          order by br_contacts.created_at, br_contacts.id
          limit 1
        ) as phone on true
        where br_clients.workspace_id = @workspaceId::uuid
          and (@clientId = '' or br_clients.person_id::text = @clientId)
        order by br_natural_persons.name
      '''),
      parameters: {'workspaceId': workspaceId, 'clientId': clientId},
    );

    return rows
        .map((row) => ClientModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  /// One transaction, so the person, its details, its contacts, its client
  /// role and its change are saved together or not at all.
  Future<ClientEntity> insert(
    String workspaceId,
    ClientParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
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
          insert into br_natural_persons (person_id, workspace_id, name, cpf)
          select id, workspace_id, @name, @cpf from new_person
          returning person_id, workspace_id, name, cpf
        ),
        new_contacts as (
          insert into br_contacts (
            person_id, workspace_id, contact_type_id, value
          )
          select person_id, workspace_id, br_contact_types.id, contact.value
          from new_natural_person,
            (values ('email', @email::text), ('phone', @phone::text))
              as contact (code, value)
          join br_contact_types on br_contact_types.code = contact.code
          where contact.value <> ''
        ),
        new_client as (
          insert into br_clients (person_id, workspace_id)
          select person_id, workspace_id from new_natural_person
        )
        select
          person_id as id, name, cpf,
          @email::text as email, @phone::text as phone
        from new_natural_person
      '''),
        parameters: {'workspaceId': workspaceId, ...valuesOf(params)},
      );
      final client = ClientModel.fromColumns(rows.single.toColumnMap());

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.person,
        recordId: client.id,
        changeType: ChangeTypeEnum.created,
        changedByUserId: changedByUserId,
        recordData: client.toChangeData(),
      );

      return client;
    });
  }

  /// Null when the workspace has no such client.
  Future<ClientEntity?> update(
    String workspaceId,
    String clientId,
    ClientParams params, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final rows = await transaction.execute(
        Sql.named('''
          update br_natural_persons set
            name = @name, cpf = @cpf, updated_at = now()
          where workspace_id = @workspaceId::uuid
            and person_id::text = @clientId
            and person_id in (select person_id from br_clients)
          returning person_id as id, name, cpf,
            @email::text as email, @phone::text as phone
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'clientId': clientId,
          ...valuesOf(params),
        },
      );

      if (rows.isEmpty) {
        return null;
      }

      await transaction.execute(
        Sql.named('''
          delete from br_contacts
          where person_id::text = @clientId
            and contact_type_id in (
              select id from br_contact_types where code in ('email', 'phone')
            )
        '''),
        parameters: {'clientId': clientId},
      );

      await transaction.execute(
        Sql.named('''
          insert into br_contacts (
            person_id, workspace_id, contact_type_id, value
          )
          select
            @clientId::uuid, @workspaceId::uuid, br_contact_types.id,
            contact.value
          from (values ('email', @email::text), ('phone', @phone::text))
            as contact (code, value)
          join br_contact_types on br_contact_types.code = contact.code
          where contact.value <> ''
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'clientId': clientId,
          'email': params.email,
          'phone': params.phone,
        },
      );

      final client = ClientModel.fromColumns(rows.single.toColumnMap());

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.person,
        recordId: client.id,
        changeType: ChangeTypeEnum.updated,
        changedByUserId: changedByUserId,
        recordData: client.toChangeData(),
      );

      return client;
    });
  }

  /// Whether the workspace had such a client. Removes the person with it.
  ///
  /// REFACTOR: once a person can hold other roles (professional), remove only
  /// the client role when another one remains.
  Future<bool> delete(
    String workspaceId,
    String clientId, {
    required String changedByUserId,
  }) {
    return database.runTx((transaction) async {
      final clients = await select(
        transaction,
        workspaceId,
        clientId: clientId,
      );

      if (clients.isEmpty) {
        return false;
      }

      await transaction.execute(
        Sql.named('''
          delete from br_persons
          where workspace_id = @workspaceId::uuid and id::text = @clientId
        '''),
        parameters: {'workspaceId': workspaceId, 'clientId': clientId},
      );

      await changes.append(
        transaction,
        workspaceId: workspaceId,
        recordType: ChangeRecordTypeEnum.person,
        recordId: clientId,
        changeType: ChangeTypeEnum.deleted,
        changedByUserId: changedByUserId,
        recordData: clients.single.toChangeData(),
      );

      return true;
    });
  }

  Map<String, Object?> valuesOf(ClientParams params) {
    return {
      'name': params.name,
      'cpf': params.cpf,
      'email': params.email,
      'phone': params.phone,
    };
  }
}
