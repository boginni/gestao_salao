class UploadUrlParams {
  const UploadUrlParams({
    required this.objectPath,
    required this.contentType,
    required this.maxSizeBytes,
  });

  /// Segments of letters, digits, `.`, `_` and `-`, joined by `/`:
  /// `workspaces/<id>/files/<fileId>/original`.
  final String objectPath;

  /// The upload must send exactly this `content-type`.
  final String contentType;

  /// The bucket refuses a larger body.
  final int maxSizeBytes;
}
