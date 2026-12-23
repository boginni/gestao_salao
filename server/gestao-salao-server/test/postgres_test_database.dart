import 'dart:io';

import 'package:gestao_salao_server/src/external/datasources/migration_datasource.dart';
import 'package:gestao_salao_server/src/external/env_file_reader.dart';
import 'package:postgres/postgres.dart';

/// A throwaway copy of the schema for datasource tests: the database from
/// `.env`, in a schema of its own, rebuilt from `migrations/` on every
/// [open] and dropped on [close]. The app's own tables in `public` are never
/// touched. Each test file takes its own [schemaName], since `dart test` runs
/// files at the same time.
class PostgresTestDatabase {
  PostgresTestDatabase({
    required this.schemaName,
    this.environmentReader = const EnvFileReader(),
  });

  final String schemaName;

  final EnvFileReader environmentReader;

  Pool<void>? _pool;

  Future<Pool<void>> open() async {
    if (schemaName == 'public') {
      throw ArgumentError('The tests would wipe the public schema.');
    }

    final endpoint = _endpointFromEnvironment();
    final setUpConnection = await Connection.open(
      endpoint,
      settings: const ConnectionSettings(sslMode: SslMode.disable),
    );

    try {
      await setUpConnection.execute(
        'drop schema if exists $schemaName cascade',
      );
      await setUpConnection.execute('create schema $schemaName');
      await setUpConnection.execute('set search_path to $schemaName');
      await MigrationDatasource(
        setUpConnection,
        migrationsDirectory: Directory('migrations'),
      ).applyPending();
    } finally {
      await setUpConnection.close();
    }

    final pool = Pool<void>.withEndpoints(
      [endpoint],
      settings: PoolSettings(
        sslMode: SslMode.disable,
        resetSession: false,
        onOpen: (connection) async {
          await connection.execute('set search_path to $schemaName');
        },
      ),
    );
    _pool = pool;

    return pool;
  }

  Future<void> close() async {
    await _pool?.close();

    final tearDownConnection = await Connection.open(
      _endpointFromEnvironment(),
      settings: const ConnectionSettings(sslMode: SslMode.disable),
    );

    try {
      await tearDownConnection.execute(
        'drop schema if exists $schemaName cascade',
      );
    } finally {
      await tearDownConnection.close();
    }
  }

  Endpoint _endpointFromEnvironment() {
    final environment = environmentReader.readOver(Platform.environment);

    return Endpoint(
      host: environment['DATABASE_HOST'] ?? 'localhost',
      port: int.tryParse(environment['DATABASE_PORT'] ?? '') ?? 5432,
      database: environment['DATABASE_NAME'] ?? 'gestao_salao',
      username: environment['DATABASE_USER'] ?? 'gestao_salao',
      password: environment['DATABASE_PASSWORD'] ?? '',
    );
  }
}
