import 'dart:io';

import 'package:postgres/postgres.dart';

class MigrationDatasource {
  const MigrationDatasource(
    this.database, {
    required this.migrationsDirectory,
  });

  final Connection database;

  final Directory migrationsDirectory;

  /// Applies each `.sql` file not yet applied, in name order, each in its own
  /// transaction. Returns the names applied now.
  Future<List<String>> applyPending() async {
    await database.execute('''
      create table if not exists schema_migrations (
        name text primary key,
        applied_at timestamptz not null default now()
      )
    ''');

    final appliedRows = await database.execute(
      'select name from schema_migrations',
    );
    final appliedNames = appliedRows.map((row) => row.first! as String).toSet();
    final pendingFiles = await _pendingFilesExcept(appliedNames);

    for (final file in pendingFiles) {
      await _applyMigrationFile(file);
    }

    return pendingFiles.map(_nameOf).toList();
  }

  Future<List<File>> _pendingFilesExcept(Set<String> appliedNames) async {
    final files = await migrationsDirectory
        .list()
        .where((entity) => entity is File && entity.path.endsWith('.sql'))
        .cast<File>()
        .toList();

    files.sort(
      (firstFile, secondFile) => firstFile.path.compareTo(secondFile.path),
    );

    return files
        .where((file) => !appliedNames.contains(_nameOf(file)))
        .toList();
  }

  Future<void> _applyMigrationFile(File file) async {
    final sql = await file.readAsString();

    await database.runTx((transaction) async {
      await transaction.execute(sql, queryMode: QueryMode.simple);
      await transaction.execute(
        Sql.named('insert into schema_migrations (name) values (@name)'),
        parameters: {'name': _nameOf(file)},
      );
    });
  }

  String _nameOf(File file) => file.uri.pathSegments.last;
}
