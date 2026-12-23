import '../domain/nfse_authority_enum.dart';
import '../domain/server_settings.dart';

class ServerSettingsReader {
  const ServerSettingsReader(this.environment);

  final Map<String, String> environment;

  ServerSettings read() {
    final apiKey = environment['API_KEY'] ?? '';

    if (apiKey.isEmpty) {
      throw StateError('API_KEY is not set. See example.env.');
    }

    final nfseAuthority = NfseAuthorityEnum.values
        .asNameMap()[environment['NFSE_AUTHORITY']];

    if (nfseAuthority == null) {
      throw StateError(
        'NFSE_AUTHORITY is missing or unknown. See example.env.',
      );
    }

    return ServerSettings(
      port: int.tryParse(environment['PORT'] ?? '') ?? 8090,
      listenAddress: environment['LISTEN_ADDRESS'] ?? '127.0.0.1',
      apiKey: apiKey,
      nfseAuthority: nfseAuthority,
    );
  }
}
