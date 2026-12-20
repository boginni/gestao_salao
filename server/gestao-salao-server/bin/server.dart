import 'dart:io';

import 'package:gestao_salao_server/gestao_salao_server.dart';
import 'package:gestao_salao_server/src/external/env_file_reader.dart';
import 'package:gestao_salao_server/src/external/server_settings_reader.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main() async {
  final settings = ServerSettingsReader(
    const EnvFileReader().readOver(Platform.environment),
  ).read();

  final database = Pool.withEndpoints(
    [
      Endpoint(
        host: settings.databaseHost,
        port: settings.databasePort,
        database: settings.databaseName,
        username: settings.databaseUser,
        password: settings.databasePassword,
      ),
    ],
    settings: const PoolSettings(
      maxConnectionCount: 10,
      sslMode: SslMode.disable,
    ),
  );

  final serviceAccountClient = await clientViaServiceAccount(
    ServiceAccountCredentials.fromJson(
      await File(settings.firebaseServiceAccountFile).readAsString(),
    ),
    ['https://www.googleapis.com/auth/cloud-platform'],
  );

  final routes = ServerRoutes(
    allowedOrigin: settings.allowedOrigin,
    authentication: AuthenticationController(
      TokenRepositoryImpl(
        FirebaseTokenDatasource(
          http.Client(),
          store: GoogleCertificatesStore(),
          projectId: settings.firebaseProjectId,
        ),
      ),
      UserRepositoryImpl(PostgresUserDatasource(database)),
    ),
    workspaces: WorkspacesController(
      WorkspaceRepositoryImpl(
        PostgresWorkspaceDatasource(database),
        PostgresMemberDatasource(database),
      ),
    ),
    members: MembersController(
      MemberRepositoryImpl(
        PostgresMemberDatasource(database),
        FirebaseAccountDatasource(
          serviceAccountClient,
          projectId: settings.firebaseProjectId,
        ),
      ),
    ),
    legalEntities: LegalEntitiesController(
      LegalEntityRepositoryImpl(
        PostgresLegalEntityDatasource(database),
        PostgresMemberDatasource(database),
      ),
    ),
    locations: LocationsController(
      LocationRepositoryImpl(
        PostgresLocationDatasource(database),
        PostgresLegalEntityDatasource(database),
        PostgresMemberDatasource(database),
      ),
    ),
  );

  final server = await shelf_io.serve(
    routes.handler,
    settings.listenAddress,
    settings.port,
  );

  stdout.writeln('Listening on http://${server.address.host}:${server.port}');
}
