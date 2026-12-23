/// Everything a signature covers. Changing any of it in the URL breaks the
/// signature.
class ObjectSignatureParams {
  const ObjectSignatureParams({
    required this.method,
    required this.objectPath,
    required this.contentType,
    required this.maxSizeBytes,
    required this.expiresAtSeconds,
  });

  /// `PUT`, `GET` or `DELETE`.
  final String method;

  final String objectPath;

  /// Empty for `DELETE`.
  final String contentType;

  /// 0 for anything but `PUT`.
  final int maxSizeBytes;

  /// Seconds since the Unix epoch, in UTC.
  final int expiresAtSeconds;
}
