class ServerSettings {
  const ServerSettings({
    required this.port,
    required this.listenAddress,
    required this.signingKey,
    required this.storageDirectory,
    required this.allowedOrigin,
  });

  final int port;

  /// `127.0.0.1` keeps the bucket reachable only from this machine.
  final String listenAddress;

  /// The same key the calling server signs URLs with.
  final String signingKey;

  /// Where objects are kept, one file per object path.
  final String storageDirectory;

  /// The app's origin for browsers, or `*`.
  final String allowedOrigin;
}
