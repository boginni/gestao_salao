import 'package:file_bucket_self_hosted/file_bucket_self_hosted.dart';
import 'package:shelf/shelf.dart';

import '../../domain/failures/object_not_found_failure.dart';
import '../../domain/failures/object_too_large_failure.dart';
import '../../domain/repositories/object_storage_repository.dart';

/// Every call needs a URL signed for its method and path that hasn't
/// expired; anything else is 403, so a guess tells nothing. An upload's
/// media type must be the signed one; parameters such as `charset` are
/// ignored, since clients add them on their own.
class ObjectsController {
  const ObjectsController(
    this.repository, {
    required this.signatureFormat,
    this.pathFormat = const ObjectPathFormat(),
    this.currentTime = DateTime.now,
  });

  final ObjectStorageRepository repository;

  final ObjectSignatureFormat signatureFormat;

  final ObjectPathFormat pathFormat;

  final DateTime Function() currentTime;

  Future<Response> put(Request request, String objectPath) async {
    final signedParams = signedParamsOf(request, 'PUT', objectPath);

    if (signedParams == null) {
      return Response.forbidden('');
    }

    final sentMediaType = request.mimeType ?? '';
    final sentLength = request.contentLength ?? 0;
    final isSignedContentType =
        sentMediaType == signedParams.contentType.toLowerCase();
    final isWithinSignedSize = sentLength <= signedParams.maxSizeBytes;

    if (isSignedContentType == false) {
      return Response.forbidden('');
    }

    if (isWithinSignedSize == false) {
      return Response(413);
    }

    final writeResult = await repository.write(
      objectPath,
      request.read(),
      signedParams.maxSizeBytes,
    );

    if (writeResult.isFailure) {
      if (writeResult.failure is ObjectTooLargeFailure) {
        return Response(413);
      }

      writeResult.failure.throwError();
    }

    return Response(204);
  }

  Future<Response> get(Request request, String objectPath) async {
    final signedParams = signedParamsOf(request, 'GET', objectPath);

    if (signedParams == null) {
      return Response.forbidden('');
    }

    final readResult = await repository.read(objectPath);

    if (readResult.isFailure) {
      if (readResult.failure is ObjectNotFoundFailure) {
        return Response.notFound('');
      }

      readResult.failure.throwError();
    }

    return Response.ok(
      readResult.success,
      headers: {
        'content-type': signedParams.contentType,
        'cache-control': 'private, max-age=300',
      },
    );
  }

  Future<Response> delete(Request request, String objectPath) async {
    final signedParams = signedParamsOf(request, 'DELETE', objectPath);

    if (signedParams == null) {
      return Response.forbidden('');
    }

    final deleteResult = await repository.delete(objectPath);

    if (deleteResult.isFailure) {
      deleteResult.failure.throwError();
    }

    return Response(204);
  }

  /// Null when the path, the expiry or the signature doesn't hold.
  ObjectSignatureParams? signedParamsOf(
    Request request,
    String method,
    String objectPath,
  ) {
    final query = request.url.queryParameters;
    final expiresAtSeconds = int.tryParse(query['expires'] ?? '') ?? 0;
    final nowSeconds = currentTime().toUtc().millisecondsSinceEpoch ~/ 1000;
    final isValidPath = pathFormat.isValid(objectPath);
    final hasExpired = expiresAtSeconds < nowSeconds;

    if (isValidPath == false || hasExpired) {
      return null;
    }

    final params = ObjectSignatureParams(
      method: method,
      objectPath: objectPath,
      contentType: query['type'] ?? '',
      maxSizeBytes: int.tryParse(query['size'] ?? '') ?? 0,
      expiresAtSeconds: expiresAtSeconds,
    );
    final isSigned = signatureFormat.isSignatureOf(
      params,
      query['signature'] ?? '',
    );

    return isSigned ? params : null;
  }
}
