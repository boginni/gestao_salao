import '../entities/file_owner_enum.dart';
import 'file_upload_params.dart';

/// The file the app just uploaded, with the same name, type and size it
/// asked to upload.
class FileAttachmentParams {
  const FileAttachmentParams({
    required this.fileId,
    required this.file,
    required this.owner,
    required this.ownerId,
  });

  final String fileId;

  final FileUploadParams file;

  final FileOwnerEnum owner;

  final String ownerId;
}
