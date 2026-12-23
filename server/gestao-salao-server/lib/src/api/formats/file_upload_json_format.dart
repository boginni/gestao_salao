import '../../domain/dto/entities/file_upload_entity.dart';

class FileUploadJsonFormat {
  const FileUploadJsonFormat();

  Map<String, Object?> toJson(FileUploadEntity fileUpload) {
    final upload = fileUpload.upload;

    return {
      'fileId': fileUpload.fileId,
      'uploadUrl': upload.url.toString(),
      'uploadMethod': upload.method,
      'uploadHeaders': upload.headers,
      'expiresAt': upload.expiresAt.toIso8601String(),
    };
  }
}
