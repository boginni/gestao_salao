import 'dart:io';

import 'package:gestao_salao_server/src/external/datasources/migration_datasource.dart';
import 'package:gestao_salao_server/src/external/env_file_reader.dart';
import 'package:gestao_salao_server/src/external/server_settings_reader.dart';
import 'package:postgres/postgres.dart';

Future<void> main() async {
  final settings = ServerSettingsReader(
    const EnvFileReader().readOver(Platform.environment),
  ).read();

  final connection = await Connection.open(
    Endpoint(
      host: settings.databaseHost,
      port: settings.databasePort,
      database: settings.databaseName,
      username: settings.databaseUser,
      password: settings.databasePassword,
    ),
    settings: const ConnectionSettings(sslMode: SslMode.disable),
  );

  try {
    final appliedNames = await MigrationDatasource(
      connection,
      migrationsDirectory: Directory('migrations'),
    ).applyPending();

    stdout.writeln(
      appliedNames.isEmpty
          ? 'Nothing to apply.'
          : 'Applied: ${appliedNames.join(', ')}',
    );
  } finally {
    await connection.close();
  }
}
