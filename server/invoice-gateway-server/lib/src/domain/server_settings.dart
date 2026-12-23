import 'nfse_authority_enum.dart';

class ServerSettings {
  const ServerSettings({
    required this.port,
    required this.listenAddress,
    required this.apiKey,
    required this.nfseAuthority,
  });

  final int port;

  /// `127.0.0.1` keeps the gateway reachable only from the same machine.
  final String listenAddress;

  final String apiKey;

  final NfseAuthorityEnum nfseAuthority;
}
