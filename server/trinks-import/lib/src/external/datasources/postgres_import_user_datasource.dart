import 'package:postgres/postgres.dart';

/// Who the import is done as: a user who has signed in to Gestão Salão.
class PostgresImportUserDatasource {
  const PostgresImportUserDatasource(this.database);

  final Pool<void> database;

  /// Null when nobody with [email] has signed in.
  Future<String?> findIdByEmail(String email) async {
    final rows = await database.execute(
      Sql.named('select id from ac_users where lower(email) = lower(@email)'),
      parameters: {'email': email.trim()},
    );

    return rows.firstOrNull?.toColumnMap()['id']?.toString();
  }
}
