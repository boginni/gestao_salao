import '../../../domain/dto/entities/stored_file_entity.dart';

class StoredFileModel extends StoredFileEntity {
  const StoredFileModel({
    required super.id,
    required super.name,
    required super.contentType,
    required super.sizeBytes,
    required super.uploadedByEmail,
    required super.createdAt,
    required super.downloadUrl,
  });

  factory StoredFileModel.fromJson(Map<String, dynamic> json) {
    return StoredFileModel(
      id: json['id'] as String,
      name: json['name'] as String,
      contentType: json['contentType'] as String,
      sizeBytes: json['sizeBytes'] as int,
      uploadedByEmail: json['uploadedByEmail'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      downloadUrl: json['downloadUrl'] as String,
    );
  }
}
