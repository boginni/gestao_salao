import '../../domain/dto/entities/stored_file_entity.dart';

class StoredFileJsonFormat {
  const StoredFileJsonFormat();

  Map<String, Object?> toJson(StoredFileEntity storedFile) {
    return {
      'id': storedFile.id,
      'name': storedFile.name,
      'contentType': storedFile.contentType,
      'sizeBytes': storedFile.sizeBytes,
      'uploadedByEmail': storedFile.uploadedByEmail,
      'createdAt': storedFile.createdAt.toIso8601String(),
      'downloadUrl': storedFile.downloadUrl,
    };
  }
}
