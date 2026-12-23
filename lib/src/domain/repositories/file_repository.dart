import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/file_owner_enum.dart';
import '../dto/entities/picked_file_entity.dart';
import '../dto/entities/stored_file_entity.dart';

/// Every member sees files and handles a client's or a session's; only
/// owners and admins handle a catalog item's. Anyone else gets a
/// `WorkspaceAccessDeniedFailure`.
abstract interface class FileRepository {
  Future<Result<List<StoredFileEntity>>> findByOwner(
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId,
  );

  /// Sends the bytes straight to the bucket, then attaches the file. Fails
  /// with `InvalidFileFailure` for a file the server refuses.
  Future<Result<StoredFileEntity>> upload(
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId,
    PickedFileEntity pickedFile,
  );

  Future<Result<void>> delete(String workspaceId, String fileId);
}
