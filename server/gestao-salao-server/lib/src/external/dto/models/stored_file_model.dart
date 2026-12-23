import '../../../domain/dto/entities/stored_file_entity.dart';

class StoredFileModel extends StoredFileEntity {
  const StoredFileModel({
    required super.id,
    required super.name,
    required super.contentType,
    required super.sizeBytes,
    required super.uploadedByEmail,
    required super.createdAt,
    required super.objectPath,
  });

  factory StoredFileModel.fromColumns(Map<String, dynamic> columns) {
    return StoredFileModel(
      id: columns['id'].toString(),
      name: columns['name'] as String,
      contentType: columns['content_type'] as String,
      sizeBytes: columns['size_bytes'] as int,
      uploadedByEmail: columns['uploaded_by_email'] as String? ?? '',
      createdAt: (columns['created_at'] as DateTime).toUtc(),
      objectPath: columns['bucket_path'] as String,
    );
  }
}
