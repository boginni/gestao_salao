import 'package:dio/dio.dart';

import '../../domain/dto/entities/file_owner_enum.dart';
import '../../domain/dto/entities/picked_file_entity.dart';
import '../../domain/dto/entities/stored_file_entity.dart';
import '../../domain/failures/file_owner_not_found_failure.dart';
import '../../domain/failures/invalid_file_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../dto/models/file_upload_model.dart';
import '../dto/models/stored_file_model.dart';

/// The server's side of files. Throws `WorkspaceAccessDeniedFailure`,
/// `InvalidFileFailure` and `FileOwnerNotFoundFailure` as it answers them.
class FileDatasource {
  const FileDatasource(this.dio);

  final Dio dio;

  String workspacePath(String workspaceId) {
    return '/workspaces/${Uri.encodeComponent(workspaceId)}';
  }

  String ownerFilesPath(
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId,
  ) {
    final ownerSegment = switch (owner) {
      FileOwnerEnum.catalogItem => 'catalog-items',
      FileOwnerEnum.client => 'clients',
      FileOwnerEnum.session => 'sessions',
    };

    return '${workspacePath(workspaceId)}/$ownerSegment'
        '/${Uri.encodeComponent(ownerId)}/files';
  }

  Future<List<StoredFileEntity>> findByOwner(
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId,
  ) async {
    try {
      final response = await dio.get<List<dynamic>>(
        ownerFilesPath(workspaceId, owner, ownerId),
      );
      final storedFiles = response.data ?? [];

      return storedFiles
          .cast<Map<String, dynamic>>()
          .map(StoredFileModel.fromJson)
          .toList();
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<FileUploadModel> prepareUpload(
    String workspaceId,
    PickedFileEntity pickedFile,
  ) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '${workspacePath(workspaceId)}/file-uploads',
        data: {
          'name': pickedFile.name,
          'contentType': pickedFile.contentType,
          'sizeBytes': pickedFile.bytes.length,
        },
      );

      return FileUploadModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<StoredFileEntity> attach(
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId, {
    required String fileId,
    required PickedFileEntity pickedFile,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ownerFilesPath(workspaceId, owner, ownerId),
        data: {
          'fileId': fileId,
          'name': pickedFile.name,
          'contentType': pickedFile.contentType,
          'sizeBytes': pickedFile.bytes.length,
        },
      );

      return StoredFileModel.fromJson(response.data ?? {});
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  Future<void> delete(String workspaceId, String fileId) async {
    try {
      await dio.delete<void>(
        '${workspacePath(workspaceId)}/files/${Uri.encodeComponent(fileId)}',
      );
    } on DioException catch (error) {
      throw failureFromAnswer(error);
    }
  }

  /// The server's expected answers, or the error itself.
  Exception failureFromAnswer(DioException error) {
    return switch (error.response?.statusCode) {
      400 => InvalidFileFailure(error.stackTrace),
      403 => WorkspaceAccessDeniedFailure(error.stackTrace),
      404 => FileOwnerNotFoundFailure(error.stackTrace),
      _ => error,
    };
  }
}
