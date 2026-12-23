import '../../domain/dto/params/file_upload_params.dart';

/// `{"name": "foto.jpg", "contentType": "image/jpeg", "sizeBytes": 120394}`.
class FileUploadParamsJsonFormat {
  const FileUploadParamsJsonFormat();

  FileUploadParams fromJson(Map<String, dynamic> json) {
    final sizeBytes = json['sizeBytes'];

    return FileUploadParams(
      name: json['name'] is String ? json['name'] as String : '',
      contentType: json['contentType'] is String
          ? json['contentType'] as String
          : '',
      sizeBytes: sizeBytes is int ? sizeBytes : null,
    );
  }
}
