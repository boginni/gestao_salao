import '../dto/params/object_signature_params.dart';
import 'object_signature_format.dart';

/// `<bucketUrl>/objects/<path>?type=…&size=…&expires=…&signature=…`. The
/// bucket server reads the same query names back.
class ObjectUrlFormat {
  const ObjectUrlFormat({
    required this.bucketUrl,
    required this.signatureFormat,
  });

  /// Where the app reaches the bucket, without a trailing `/`.
  final Uri bucketUrl;

  final ObjectSignatureFormat signatureFormat;

  Uri urlOf(ObjectSignatureParams params) {
    return bucketUrl.replace(
      path: '${bucketUrl.path}/objects/${params.objectPath}',
      queryParameters: {
        'type': params.contentType,
        'size': '${params.maxSizeBytes}',
        'expires': '${params.expiresAtSeconds}',
        'signature': signatureFormat.signatureOf(params),
      },
    );
  }
}
