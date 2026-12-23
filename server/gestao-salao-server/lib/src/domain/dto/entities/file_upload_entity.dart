import 'package:file_bucket_core/file_bucket_core.dart';

/// Where the app sends the bytes, and the id to attach the file with once
/// they are there.
class FileUploadEntity {
  const FileUploadEntity({required this.fileId, required this.upload});

  final String fileId;

  final SignedUrlEntity upload;
}
