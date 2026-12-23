import 'dart:io';

import 'package:file_bucket_self_hosted/file_bucket_self_hosted.dart';
import 'package:gestao_salao_server/gestao_salao_server.dart';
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

  const changes = PostgresChangeDatasource();
  final members = PostgresMemberDatasource(database, changes);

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
        PostgresWorkspaceDatasource(database, members, changes),
        members,
        PostgresInvoiceDatasource(database),
      ),
    ),
    members: MembersController(
      MemberRepositoryImpl(
        members,
        FirebaseAccountDatasource(
          serviceAccountClient,
          projectId: settings.firebaseProjectId,
        ),
      ),
    ),
    legalEntities: LegalEntitiesController(
      LegalEntityRepositoryImpl(
        PostgresLegalEntityDatasource(database, changes),
        members,
      ),
    ),
    locations: LocationsController(
      LocationRepositoryImpl(
        PostgresLocationDatasource(database, changes),
        PostgresLegalEntityDatasource(database, changes),
        members,
      ),
    ),
    sessions: SessionsController(
      SessionRepositoryImpl(
        PostgresSessionDatasource(database, changes),
        PostgresCatalogItemDatasource(database, changes),
        members,
      ),
    ),
    files: FilesController(
      FileRepositoryImpl(
        PostgresFileDatasource(database),
        members,
        SelfHostedFileBucketRepositoryImpl(
          SelfHostedBucketDatasource(http.Client()),
          urlFormat: ObjectUrlFormat(
            bucketUrl: Uri.parse(settings.fileBucketUrl),
            signatureFormat: ObjectSignatureFormat(
              signingKey: settings.fileBucketSigningKey,
            ),
          ),
        ),
      ),
    ),
    clients: ClientsController(
      ClientRepositoryImpl(
        PostgresClientDatasource(database, changes),
        members,
      ),
    ),
    catalogItems: CatalogItemsController(
      CatalogItemRepositoryImpl(
        PostgresCatalogItemDatasource(database, changes),
        members,
      ),
    ),
    financialRecords: FinancialRecordsController(
      FinancialRecordRepositoryImpl(
        PostgresFinancialRecordDatasource(database),
        members,
      ),
    ),
    stockMovements: StockMovementsController(
      StockMovementRepositoryImpl(
        PostgresStockMovementDatasource(database),
        PostgresCatalogItemDatasource(database, changes),
        members,
      ),
    ),
    priceTables: PriceTablesController(
      PriceTableRepositoryImpl(
        PostgresPriceTableDatasource(database, changes),
        members,
      ),
    ),
    invoices: InvoicesController(
      InvoiceRepositoryImpl(
        PostgresInvoiceDatasource(database),
        InvoiceGatewayDatasource(
          http.Client(),
          baseUrl: settings.invoiceGatewayUrl,
          apiKey: settings.invoiceGatewayApiKey,
        ),
        members,
        PostgresLegalEntityDatasource(database, changes),
        PostgresClientDatasource(database, changes),
        PostgresCatalogItemDatasource(database, changes),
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
