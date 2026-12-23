import 'dart:convert';

import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/invoice_entity.dart';
import '../../domain/dto/entities/invoice_event_kind_enum.dart';
import '../../domain/dto/entities/invoice_summary_entity.dart';
import '../dto/models/invoice_event_model.dart';
import '../dto/models/invoice_status_model.dart';
import '../dto/models/invoice_summary_model.dart';

/// Invoice events are only ever inserted: the schema refuses changing or
/// deleting them.
class PostgresInvoiceDatasource {
  const PostgresInvoiceDatasource(
    this.database, {
    this.statusModel = const InvoiceStatusModel(),
  });

  final Pool<void> database;

  final InvoiceStatusModel statusModel;

  Future<List<InvoiceSummaryEntity>> findByWorkspace(String workspaceId) async {
    final rows = await database.execute(
      Sql.named('''
        select
          fn_invoices.id, fn_invoices.series, fn_invoices.number, fn_invoices.created_at,
          last_event.kind as last_event_kind,
          last_event.data -> 'taker' ->> 'name' as taker_name,
          (last_event.data ->> 'totalCents')::integer as total_cents
        from fn_invoices
        join lateral (
          select
            (select code from fn_invoice_event_types
              where fn_invoice_event_types.id = event_type_id) as kind,
            data
          from fn_invoice_events
          where fn_invoice_events.invoice_id = fn_invoices.id
          order by sequence desc
          limit 1
        ) as last_event on true
        where fn_invoices.workspace_id = @workspaceId::uuid
        order by fn_invoices.created_at desc
      '''),
      parameters: {'workspaceId': workspaceId},
    );

    return rows
        .map((row) => InvoiceSummaryModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  Future<InvoiceEntity?> findById(String workspaceId, String invoiceId) async {
    final invoiceRows = await database.execute(
      Sql.named('''
        select id, series, number, created_at from fn_invoices
        where workspace_id = @workspaceId::uuid and id = @invoiceId::uuid
      '''),
      parameters: {'workspaceId': workspaceId, 'invoiceId': invoiceId},
    );

    if (invoiceRows.isEmpty) {
      return null;
    }

    final eventRows = await database.execute(
      Sql.named('''
        select
          fn_invoice_events.id, fn_invoice_events.sequence,
          fn_invoice_event_types.code as kind,
          fn_invoice_events.created_at, fn_invoice_events.data,
          fn_invoice_events.request_body, fn_invoice_events.response_body,
          ac_users.email as created_by_email
        from fn_invoice_events
        join ac_users on ac_users.id = fn_invoice_events.created_by_user_id
        join fn_invoice_event_types
          on fn_invoice_event_types.id = fn_invoice_events.event_type_id
        where fn_invoice_events.invoice_id = @invoiceId::uuid
        order by fn_invoice_events.sequence
      '''),
      parameters: {'invoiceId': invoiceId},
    );
    final invoiceColumns = invoiceRows.first.toColumnMap();
    final events = eventRows
        .map((row) => InvoiceEventModel.fromColumns(row.toColumnMap()))
        .toList();

    return InvoiceEntity(
      id: invoiceColumns['id'].toString(),
      series: invoiceColumns['series'] as String,
      number: invoiceColumns['number'] as int,
      status: statusModel.fromLastEventKind(events.last.kind),
      createdAt: invoiceColumns['created_at'] as DateTime,
      events: events,
    );
  }

  /// REFACTOR: two invoices numbered at the same time get the same number,
  /// and the second fails on the unique constraint; reserve numbers in the
  /// insert's transaction once that matters.
  Future<int> findNextNumber(String legalEntityId, String series) async {
    final rows = await database.execute(
      Sql.named('''
        select coalesce(max(number), 0) + 1 as next_number from fn_invoices
        where legal_entity_id = @legalEntityId::uuid and series = @series
      '''),
      parameters: {'legalEntityId': legalEntityId, 'series': series},
    );

    return rows.first.toColumnMap()['next_number'] as int;
  }

  Future<bool> existsInWorkspace(String workspaceId) async {
    final rows = await database.execute(
      Sql.named(
        'select 1 from fn_invoices where workspace_id = @workspaceId::uuid limit 1',
      ),
      parameters: {'workspaceId': workspaceId},
    );

    return rows.isNotEmpty;
  }

  /// The invoice and its first event, in one transaction. Answers the
  /// invoice's id.
  Future<String> insertWithFirstEvent({
    required String workspaceId,
    required String legalEntityId,
    required String series,
    required int number,
    required String createdByUserId,
    required InvoiceEventKindEnum kind,
    required Map<String, dynamic> invoiceData,
    required String? requestBody,
  }) {
    return database.runTx((transaction) async {
      final invoiceRows = await transaction.execute(
        Sql.named('''
          insert into fn_invoices (workspace_id, legal_entity_id, series, number)
          values (
            @workspaceId::uuid, @legalEntityId::uuid, @series, @number
          )
          returning id
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'legalEntityId': legalEntityId,
          'series': series,
          'number': number,
        },
      );
      final invoiceId = invoiceRows.first.toColumnMap()['id'].toString();

      await transaction.execute(
        Sql.named('''
          insert into fn_invoice_events (
            invoice_id, workspace_id, sequence, event_type_id,
            created_by_user_id, data, request_body
          )
          values (
            @invoiceId::uuid,
            @workspaceId::uuid,
            1,
            (select id from fn_invoice_event_types where code = @kind),
            @createdByUserId::uuid,
            @data::jsonb,
            @requestBody
          )
        '''),
        parameters: {
          'invoiceId': invoiceId,
          'workspaceId': workspaceId,
          'kind': kind.name,
          'createdByUserId': createdByUserId,
          'data': jsonEncode(invoiceData),
          'requestBody': requestBody,
        },
      );

      return invoiceId;
    });
  }

  /// Numbered after the invoice's last event.
  Future<void> appendEvent({
    required String workspaceId,
    required String invoiceId,
    required String createdByUserId,
    required InvoiceEventKindEnum kind,
    required Map<String, dynamic> invoiceData,
    required String? requestBody,
    required String? responseBody,
  }) async {
    await insertEvent(
      database,
      workspaceId: workspaceId,
      invoiceId: invoiceId,
      createdByUserId: createdByUserId,
      kind: kind,
      invoiceData: invoiceData,
      requestBody: requestBody,
      responseBody: responseBody,
    );
  }

  /// The issued event and the money it brought in, in one transaction, so an
  /// issued invoice always has its financial record.
  Future<void> appendIssuedEvent({
    required String workspaceId,
    required String invoiceId,
    required String createdByUserId,
    required Map<String, dynamic> invoiceData,
    required String? responseBody,
    required int amountCents,
    required String description,
  }) {
    return database.runTx((transaction) async {
      await insertEvent(
        transaction,
        workspaceId: workspaceId,
        invoiceId: invoiceId,
        createdByUserId: createdByUserId,
        kind: InvoiceEventKindEnum.issued,
        invoiceData: invoiceData,
        requestBody: null,
        responseBody: responseBody,
      );
      await transaction.execute(
        Sql.named('''
          insert into fn_records (
            workspace_id, invoice_id, direction_id, amount_cents, description,
            created_by_user_id
          )
          values (
            @workspaceId::uuid,
            @invoiceId::uuid,
            (select id from fn_record_directions where code = 'incoming'),
            @amountCents,
            @description,
            @createdByUserId::uuid
          )
        '''),
        parameters: {
          'workspaceId': workspaceId,
          'invoiceId': invoiceId,
          'amountCents': amountCents,
          'description': description,
          'createdByUserId': createdByUserId,
        },
      );
    });
  }

  Future<void> insertEvent(
    Session session, {
    required String workspaceId,
    required String invoiceId,
    required String createdByUserId,
    required InvoiceEventKindEnum kind,
    required Map<String, dynamic> invoiceData,
    required String? requestBody,
    required String? responseBody,
  }) async {
    await session.execute(
      Sql.named('''
        insert into fn_invoice_events (
          invoice_id, workspace_id, sequence, event_type_id,
          created_by_user_id, data, request_body, response_body
        )
        select
          @invoiceId::uuid, @workspaceId::uuid, coalesce(max(sequence), 0) + 1,
          (select id from fn_invoice_event_types where code = @kind),
          @createdByUserId::uuid, @data::jsonb, @requestBody, @responseBody
        from fn_invoice_events
        where invoice_id = @invoiceId::uuid
      '''),
      parameters: {
        'invoiceId': invoiceId,
        'workspaceId': workspaceId,
        'kind': kind.name,
        'createdByUserId': createdByUserId,
        'data': jsonEncode(invoiceData),
        'requestBody': requestBody,
        'responseBody': responseBody,
      },
    );
  }
}
