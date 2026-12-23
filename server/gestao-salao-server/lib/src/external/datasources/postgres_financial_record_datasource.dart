import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/financial_record_entity.dart';
import '../../domain/dto/params/financial_record_params.dart';
import '../dto/models/financial_record_model.dart';

/// A record is its own account of who and when, so it keeps no copy in
/// `au_changes`. Records of invoices are created with their issued event, in
/// `PostgresInvoiceDatasource`.
class PostgresFinancialRecordDatasource {
  const PostgresFinancialRecordDatasource(this.database);

  final Pool<void> database;

  Future<List<FinancialRecordEntity>> findByWorkspace(String workspaceId) {
    return select(workspaceId);
  }

  /// Every record of the workspace, or only [recordId] when it is given.
  Future<List<FinancialRecordModel>> select(
    String workspaceId, {
    String recordId = '',
  }) async {
    final rows = await database.execute(
      Sql.named('''
        select
          fn_records.id,
          fn_record_directions.code as direction,
          fn_records.amount_cents,
          fn_records.description,
          fn_records.occurred_at,
          ac_users.email as created_by_email,
          fn_records.invoice_id,
          fn_invoices.series as invoice_series,
          fn_invoices.number as invoice_number
        from fn_records
        join fn_record_directions
          on fn_record_directions.id = fn_records.direction_id
        left join ac_users on ac_users.id = fn_records.created_by_user_id
        left join fn_invoices on fn_invoices.id = fn_records.invoice_id
        where fn_records.workspace_id = @workspaceId::uuid
          and (@recordId = '' or fn_records.id::text = @recordId)
        order by fn_records.occurred_at desc, fn_records.id
      '''),
      parameters: {'workspaceId': workspaceId, 'recordId': recordId},
    );

    return rows
        .map((row) => FinancialRecordModel.fromColumns(row.toColumnMap()))
        .toList();
  }

  /// [params] must be valid: they are not checked here.
  Future<FinancialRecordEntity> insert(
    String workspaceId,
    FinancialRecordParams params, {
    required String createdByUserId,
  }) async {
    final rows = await database.execute(
      Sql.named('''
        insert into fn_records (
          workspace_id, direction_id, amount_cents, description,
          created_by_user_id
        )
        values (
          @workspaceId::uuid,
          (select id from fn_record_directions where code = @direction),
          @amountCents,
          @description,
          @createdByUserId::uuid
        )
        returning id
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'direction': params.direction?.name,
        'amountCents': params.amountCents,
        'description': params.description,
        'createdByUserId': createdByUserId,
      },
    );
    final recordId = rows.single.toColumnMap()['id'].toString();

    return (await select(workspaceId, recordId: recordId)).single;
  }
}
