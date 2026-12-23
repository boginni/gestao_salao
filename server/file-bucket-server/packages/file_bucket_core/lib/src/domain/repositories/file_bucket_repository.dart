import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/signed_url_entity.dart';
import '../dto/params/download_url_params.dart';
import '../dto/params/upload_url_params.dart';

/// One implementation per provider: self-hosted, S3-compatible, Firebase
/// Storage. The caller's server signs; the bytes go straight between the app
/// and the bucket.
abstract interface class FileBucketRepository {
  Future<Result<SignedUrlEntity>> signUpload(UploadUrlParams params);

  Future<Result<SignedUrlEntity>> signDownload(DownloadUrlParams params);

  /// Succeeds also when the object was already gone.
  Future<Result<void>> delete(String objectPath);
}
