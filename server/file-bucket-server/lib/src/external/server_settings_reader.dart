import '../domain/server_settings.dart';

class ServerSettingsReader {
  const ServerSettingsReader(this.environment);

  final Map<String, String> environment;

  ServerSettings read() {
    final signingKey = environment['SIGNING_KEY'] ?? '';
    final storageDirectory = environment['STORAGE_DIRECTORY'] ?? '';

    if (signingKey.isEmpty) {
      throw StateError('SIGNING_KEY is not set. See example.env.');
    }

    if (storageDirectory.isEmpty) {
      throw StateError('STORAGE_DIRECTORY is not set. See example.env.');
    }

    return ServerSettings(
      port: int.tryParse(environment['PORT'] ?? '') ?? 8070,
      listenAddress: environment['LISTEN_ADDRESS'] ?? '127.0.0.1',
      signingKey: signingKey,
      storageDirectory: storageDirectory,
      allowedOrigin: environment['ALLOWED_ORIGIN'] ?? '*',
    );
  }
}
