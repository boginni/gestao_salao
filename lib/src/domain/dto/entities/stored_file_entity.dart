class StoredFileEntity {
  const StoredFileEntity({
    required this.id,
    required this.name,
    required this.contentType,
    required this.sizeBytes,
    required this.uploadedByEmail,
    required this.createdAt,
    required this.downloadUrl,
  });

  final String id;

  final String name;

  final String contentType;

  final int sizeBytes;

  final String uploadedByEmail;

  final DateTime createdAt;

  /// Signed by the server for a short while: load the list again for a
  /// fresh one.
  final String downloadUrl;

  bool get isImage => contentType.startsWith('image/');
}
