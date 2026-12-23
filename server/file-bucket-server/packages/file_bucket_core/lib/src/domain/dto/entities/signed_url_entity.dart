/// A URL anyone holding it may use once, until [expiresAt], for one method
/// on one object. The caller sends [headers] with it as they are.
class SignedUrlEntity {
  const SignedUrlEntity({
    required this.url,
    required this.method,
    required this.headers,
    required this.expiresAt,
  });

  final Uri url;

  final String method;

  final Map<String, String> headers;

  final DateTime expiresAt;
}
