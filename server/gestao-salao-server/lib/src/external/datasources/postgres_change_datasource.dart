import 'dart:convert';

import 'package:postgres/postgres.dart';

import '../../domain/dto/entities/change_record_type_enum.dart';
import '../../domain/dto/entities/change_type_enum.dart';

/// Appends to the audit history. Other datasources call it with their own
/// transaction, so a save and its change are kept together or not at all.
class PostgresChangeDatasource {
  const PostgresChangeDatasource({this.schemaVersion = 1});

  /// Saved in every copy, so a reader knows which fields to expect.
  final int schemaVersion;

  Future<void> append(
    Session session, {
    required String workspaceId,
    required ChangeRecordTypeEnum recordType,
    required String recordId,
    required ChangeTypeEnum changeType,
    required String changedByUserId,
    required Map<String, dynamic> recordData,
  }) async {
    await session.execute(
      Sql.named('''
        insert into au_changes (
          workspace_id, record_type_id, record_id, change_type_id,
          changed_by_user_id, data
        )
        values (
          @workspaceId::uuid,
          (select id from au_record_types where code = @recordType),
          @recordId::uuid,
          (select id from au_change_types where code = @changeType),
          @changedByUserId::uuid,
          @data::jsonb
        )
      '''),
      parameters: {
        'workspaceId': workspaceId,
        'recordType': recordType.name,
        'recordId': recordId,
        'changeType': changeType.name,
        'changedByUserId': changedByUserId,
        'data': jsonEncode({'schemaVersion': schemaVersion, ...recordData}),
      },
    );
  }
}
