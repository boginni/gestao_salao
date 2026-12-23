import 'dart:io';

import 'package:gestao_salao_server/gestao_salao_server.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:trinks_import/trinks_import.dart';

const usage = '''
Reads from Trinks and saves into Gestão Salão's database. Read only on Trinks.

  dart run bin/import.dart establishments
      Lists the establishments the API key reaches, with their ids.

  dart run bin/import.dart import --establishment=<id> --workspace=<uuid> --user=<email>
      Imports the establishment's clients, services and products into the
      workspace, as that user (an owner or admin who has signed in).
''';

Future<void> main(List<String> arguments) async {
  final environment = const EnvFileReader().readOver(Platform.environment);
  final apiKey = environment['TRINKS_API_KEY'] ?? '';
  final command = arguments.firstOrNull ?? '';
  final options = {
    for (final argument
        in arguments
            .skip(1)
            .where(
              (argument) => argument.startsWith('--') && argument.contains('='),
            ))
      argument.substring(2, argument.indexOf('=')): argument.substring(
        argument.indexOf('=') + 1,
      ),
  };

  if (apiKey.isEmpty) {
    stderr.writeln('TRINKS_API_KEY is not set. See example.env.');
    exitCode = 64;
    return;
  }

  final httpClient = http.Client();
  final database = Pool<void>.withEndpoints(
    [
      Endpoint(
        host: environment['DATABASE_HOST'] ?? 'localhost',
        port: int.tryParse(environment['DATABASE_PORT'] ?? '') ?? 5432,
        database: environment['DATABASE_NAME'] ?? 'gestao_salao',
        username: environment['DATABASE_USER'] ?? 'gestao_salao',
        password: environment['DATABASE_PASSWORD'] ?? '',
      ),
    ],
    settings: const PoolSettings(sslMode: SslMode.disable),
  );
  const changes = PostgresChangeDatasource();
  final members = PostgresMemberDatasource(database, changes);
  final catalogItems = PostgresCatalogItemDatasource(database, changes);
  final repository = TrinksImportRepositoryImpl(
    TrinksDatasource(httpClient, apiKey: apiKey),
    PostgresImportUserDatasource(database),
    ClientRepositoryImpl(PostgresClientDatasource(database, changes), members),
    CatalogItemRepositoryImpl(catalogItems, members),
    StockMovementRepositoryImpl(
      PostgresStockMovementDatasource(database),
      catalogItems,
      members,
    ),
  );

  try {
    switch (command) {
      case 'establishments':
        await listEstablishments(repository);
      case 'import':
        await importEstablishment(repository, options);
      default:
        stdout.write(usage);
        exitCode = 64;
    }
  } finally {
    httpClient.close();
    await database.close();
  }
}

Future<void> listEstablishments(TrinksImportRepository repository) async {
  final establishmentsResult = await repository.findEstablishments();

  if (establishmentsResult.isFailure) {
    stderr.writeln('Could not list: ${establishmentsResult.failure}');
    exitCode = 1;
    return;
  }

  for (final establishment in establishmentsResult.success) {
    stdout.writeln(
      '${establishment.id}\t${establishment.name}\t${establishment.cnpj}',
    );
  }
}

Future<void> importEstablishment(
  TrinksImportRepository repository,
  Map<String, String> options,
) async {
  final establishmentId = options['establishment'] ?? '';
  final workspaceId = options['workspace'] ?? '';
  final userEmail = options['user'] ?? '';
  final isMissingOption =
      establishmentId.isEmpty || workspaceId.isEmpty || userEmail.isEmpty;

  if (isMissingOption) {
    stdout.write(usage);
    exitCode = 64;
    return;
  }

  final outcomesResult = await repository.importEstablishment(
    establishmentId,
    workspaceId: workspaceId,
    importedByUserEmail: userEmail,
  );

  if (outcomesResult.isFailure) {
    stderr.writeln('Import stopped: ${outcomesResult.failure}');
    exitCode = 1;
    return;
  }

  final outcomes = outcomesResult.success;

  for (final kind in TrinksRecordKindEnum.values) {
    final outcomesOfKind = outcomes.where((outcome) => outcome.kind == kind);
    final countsByResult = {
      for (final result in TrinksImportResultEnum.values)
        result.name: outcomesOfKind
            .where((outcome) => outcome.result == result)
            .length,
    };

    stdout.writeln('${kind.name}: $countsByResult');
  }

  for (final outcome in outcomes.where(
    (outcome) => outcome.reason.isNotEmpty,
  )) {
    stdout.writeln('${outcome.kind.name} "${outcome.name}": ${outcome.reason}');
  }
}
