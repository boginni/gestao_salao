class FileUploadParams {
  const FileUploadParams({
    required this.name,
    required this.contentType,
    required this.sizeBytes,
  });

  final String name;

  final String contentType;

  final int? sizeBytes;
}
