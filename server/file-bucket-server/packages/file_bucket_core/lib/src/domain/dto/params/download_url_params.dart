class DownloadUrlParams {
  const DownloadUrlParams({
    required this.objectPath,
    required this.contentType,
  });

  final String objectPath;

  /// What the bucket answers in `content-type`, since it keeps only bytes.
  final String contentType;
}
