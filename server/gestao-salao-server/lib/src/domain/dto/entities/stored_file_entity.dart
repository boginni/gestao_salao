class StoredFileEntity {
  const StoredFileEntity({
    required this.id,
    required this.name,
    required this.contentType,
    required this.sizeBytes,
    required this.uploadedByEmail,
    required this.createdAt,
    required this.objectPath,
    this.downloadUrl = '',
  });

  final String id;

  final String name;

  final String contentType;

  final int sizeBytes;

  final String uploadedByEmail;

  final DateTime createdAt;

  /// Where the original sits in the bucket; never sent to the app.
  final String objectPath;

  /// Signed for a short while; empty until the repository signs it.
  final String downloadUrl;
}
