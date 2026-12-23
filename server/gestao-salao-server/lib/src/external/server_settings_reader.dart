import '../domain/server_settings.dart';

class ServerSettingsReader {
  const ServerSettingsReader(this.environment);

  final Map<String, String> environment;

  ServerSettings read() {
    final firebaseProjectId = environment['FIREBASE_PROJECT_ID'] ?? '';

    if (firebaseProjectId.isEmpty) {
      throw StateError('FIREBASE_PROJECT_ID is not set. See example.env.');
    }

    final firebaseServiceAccountFile =
        environment['FIREBASE_SERVICE_ACCOUNT_FILE'] ?? '';

    if (firebaseServiceAccountFile.isEmpty) {
      throw StateError(
        'FIREBASE_SERVICE_ACCOUNT_FILE is not set. See example.env.',
      );
    }

    return ServerSettings(
      port: int.tryParse(environment['PORT'] ?? '') ?? 8080,
      listenAddress: environment['LISTEN_ADDRESS'] ?? '127.0.0.1',
      databaseHost: environment['DATABASE_HOST'] ?? 'localhost',
      databasePort: int.tryParse(environment['DATABASE_PORT'] ?? '') ?? 5432,
      databaseName: environment['DATABASE_NAME'] ?? 'gestao_salao',
      databaseUser: environment['DATABASE_USER'] ?? 'gestao_salao',
      databasePassword: environment['DATABASE_PASSWORD'] ?? '',
      firebaseProjectId: firebaseProjectId,
      firebaseServiceAccountFile: firebaseServiceAccountFile,
      allowedOrigin: environment['ALLOWED_ORIGIN'] ?? '*',
      invoiceGatewayUrl:
          environment['INVOICE_GATEWAY_URL'] ?? 'http://127.0.0.1:8090',
      invoiceGatewayApiKey: environment['INVOICE_GATEWAY_API_KEY'] ?? '',
      fileBucketUrl: environment['FILE_BUCKET_URL'] ?? 'http://127.0.0.1:8070',
      fileBucketSigningKey: environment['FILE_BUCKET_SIGNING_KEY'] ?? '',
    );
  }
}
