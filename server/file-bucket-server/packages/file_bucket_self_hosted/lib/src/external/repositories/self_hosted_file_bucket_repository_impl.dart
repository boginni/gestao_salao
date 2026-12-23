import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:file_bucket_core/file_bucket_core.dart';

import '../../domain/dto/params/object_signature_params.dart';
import '../../domain/logic/object_path_format.dart';
import '../../domain/logic/object_url_format.dart';
import '../datasources/self_hosted_bucket_datasource.dart';

/// Signs here, with no call to the bucket; only [delete] reaches it.
class SelfHostedFileBucketRepositoryImpl implements FileBucketRepository {
  const SelfHostedFileBucketRepositoryImpl(
    this.datasource, {
    required this.urlFormat,
    this.pathFormat = const ObjectPathFormat(),
    this.urlLifetime = const Duration(minutes: 15),
    this.currentTime = DateTime.now,
  });

  final SelfHostedBucketDatasource datasource;

  final ObjectUrlFormat urlFormat;

  final ObjectPathFormat pathFormat;

  final Duration urlLifetime;

  final DateTime Function() currentTime;

  @override
  Future<Result<SignedUrlEntity>> signUpload(UploadUrlParams params) async {
    return signed(
      method: 'PUT',
      objectPath: params.objectPath,
      contentType: params.contentType,
      maxSizeBytes: params.maxSizeBytes,
    );
  }

  @override
  Future<Result<SignedUrlEntity>> signDownload(
    DownloadUrlParams params,
  ) async {
    return signed(
      method: 'GET',
      objectPath: params.objectPath,
      contentType: params.contentType,
      maxSizeBytes: 0,
    );
  }

  @override
  Future<Result<void>> delete(String objectPath) async {
    final signedDeletionResult = signed(
      method: 'DELETE',
      objectPath: objectPath,
      contentType: '',
      maxSizeBytes: 0,
    );

    if (signedDeletionResult.isFailure) {
      return Result.failure(signedDeletionResult.failure);
    }

    try {
      return Result.success(
        await datasource.delete(signedDeletionResult.success.url),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Result<SignedUrlEntity> signed({
    required String method,
    required String objectPath,
    required String contentType,
    required int maxSizeBytes,
  }) {
    if (pathFormat.isValid(objectPath) == false) {
      return Result.failure(InvalidObjectPathFailure(StackTrace.current));
    }

    final expiresAt = currentTime().toUtc().add(urlLifetime);
    final params = ObjectSignatureParams(
      method: method,
      objectPath: objectPath,
      contentType: contentType,
      maxSizeBytes: maxSizeBytes,
      expiresAtSeconds: expiresAt.millisecondsSinceEpoch ~/ 1000,
    );

    return Result.success(
      SignedUrlEntity(
        url: urlFormat.urlOf(params),
        method: method,
        headers: {if (method == 'PUT') 'content-type': contentType},
        expiresAt: expiresAt,
      ),
    );
  }
}
