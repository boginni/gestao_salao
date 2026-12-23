class ServerSettings {
  const ServerSettings({
    required this.port,
    required this.listenAddress,
    required this.databaseHost,
    required this.databasePort,
    required this.databaseName,
    required this.databaseUser,
    required this.databasePassword,
    required this.firebaseProjectId,
    required this.firebaseServiceAccountFile,
    required this.allowedOrigin,
    required this.invoiceGatewayUrl,
    required this.invoiceGatewayApiKey,
    required this.fileBucketUrl,
    required this.fileBucketSigningKey,
  });

  final int port;

  /// `127.0.0.1` keeps the server reachable only through a proxy on the same
  /// machine; `0.0.0.0` opens it to the network (a phone on the same Wi-Fi).
  final String listenAddress;

  final String databaseHost;

  final int databasePort;

  final String databaseName;

  final String databaseUser;

  final String databasePassword;

  final String firebaseProjectId;

  /// Path to the service account's JSON key, used to create accounts for
  /// people added to a workspace.
  final String firebaseServiceAccountFile;

  final String allowedOrigin;

  /// Where `server/invoice-gateway-server` listens.
  final String invoiceGatewayUrl;

  /// The gateway's `API_KEY`. When empty or wrong, every invoice fails and
  /// its history shows the gateway's 401.
  final String invoiceGatewayApiKey;

  /// Where the app reaches `server/file-bucket-server`: phones on the
  /// network need this machine's address, not 127.0.0.1.
  final String fileBucketUrl;

  /// The bucket's `SIGNING_KEY`. When empty or wrong, the bucket refuses
  /// every upload and download with 403.
  final String fileBucketSigningKey;
}
