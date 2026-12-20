class GoogleCertificatesStore {
  Map<String, String> certificatesByKeyId = {};

  DateTime expiresAt = DateTime.fromMillisecondsSinceEpoch(0);

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
