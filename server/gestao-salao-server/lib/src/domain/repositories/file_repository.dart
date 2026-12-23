import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/file_owner_enum.dart';
import '../dto/entities/file_upload_entity.dart';
import '../dto/entities/stored_file_entity.dart';
import '../dto/params/file_attachment_params.dart';
import '../dto/params/file_upload_params.dart';

/// Uploading is two steps: [prepareUpload] signs a URL the app sends the
/// bytes to, then [attach] records the file on what it belongs to. Every
/// member sees files and handles a client's or a session's; only owners and
/// admins handle a catalog item's. Anyone else gets a
/// `WorkspaceAccessDeniedFailure`.
abstract interface class FileRepository {
  /// Fails with `InvalidFileParamsFailure` for an empty name, an unreadable
  /// type, or a size that is 0 or past the limit.
  Future<Result<FileUploadEntity>> prepareUpload(
    String workspaceId,
    FileUploadParams params, {
    required String requestedByUserId,
  });

  /// Fails with `FileNotFoundFailure` when what it belongs to isn't in the
  /// workspace.
  Future<Result<StoredFileEntity>> attach(
    String workspaceId,
    FileAttachmentParams params, {
    required String requestedByUserId,
  });

  /// In the order they were attached, each with a download URL.
  Future<Result<List<StoredFileEntity>>> findByOwner(
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId, {
    required String requestedByUserId,
  });

  /// Removes the record and the bucket's copy.
  Future<Result<void>> delete(
    String workspaceId,
    String fileId, {
    required String requestedByUserId,
  });
}
