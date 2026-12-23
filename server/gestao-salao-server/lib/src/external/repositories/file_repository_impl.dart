import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:file_bucket_core/file_bucket_core.dart';

import '../../domain/dto/entities/file_owner_enum.dart';
import '../../domain/dto/entities/file_upload_entity.dart';
import '../../domain/dto/entities/stored_file_entity.dart';
import '../../domain/dto/params/file_attachment_params.dart';
import '../../domain/dto/params/file_upload_params.dart';
import '../../domain/failures/file_not_found_failure.dart';
import '../../domain/failures/invalid_file_params_failure.dart';
import '../../domain/failures/workspace_access_denied_failure.dart';
import '../../domain/logic/file_object_path_format.dart';
import '../../domain/repositories/file_repository.dart';
import '../datasources/postgres_file_datasource.dart';
import '../datasources/postgres_member_datasource.dart';

/// REFACTOR: [attach] trusts that the bytes reached the bucket; a check of
/// the object comes with the cleanup job.
class FileRepositoryImpl implements FileRepository {
  const FileRepositoryImpl(
    this.datasource,
    this.memberDatasource,
    this.bucket, {
    this.pathFormat = const FileObjectPathFormat(),
    this.maxSizeBytes = 20 * 1024 * 1024,
  });

  final PostgresFileDatasource datasource;

  final PostgresMemberDatasource memberDatasource;

  final FileBucketRepository bucket;

  final FileObjectPathFormat pathFormat;

  final int maxSizeBytes;

  Future<bool> cannotHandle(
    String workspaceId,
    FileOwnerEnum owner,
    String userId,
  ) async {
    final role = await memberDatasource.findRole(workspaceId, userId);

    if (role == null) {
      return true;
    }

    if (owner != FileOwnerEnum.catalogItem) {
      return false;
    }

    final canManage = await memberDatasource.canManageMembers(
      workspaceId,
      userId: userId,
    );

    return canManage == false;
  }

  FileUploadParams normalized(FileUploadParams params) {
    return FileUploadParams(
      name: params.name.trim(),
      contentType: params.contentType.trim().toLowerCase(),
      sizeBytes: params.sizeBytes,
    );
  }

  bool isValid(FileUploadParams params) {
    final sizeBytes = params.sizeBytes;
    final hasName = params.name.isNotEmpty;
    final isReadableType = RegExp(
      r'^[a-z0-9.+-]+/[a-z0-9.+-]+$',
    ).hasMatch(params.contentType);
    final isWithinSize =
        sizeBytes != null && sizeBytes > 0 && sizeBytes <= maxSizeBytes;

    return hasName && isReadableType && isWithinSize;
  }

  @override
  Future<Result<FileUploadEntity>> prepareUpload(
    String workspaceId,
    FileUploadParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedParams = normalized(params);

    if (isValid(normalizedParams) == false) {
      return Result.failure(InvalidFileParamsFailure(StackTrace.current));
    }

    try {
      final role = await memberDatasource.findRole(
        workspaceId,
        requestedByUserId,
      );

      if (role == null) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final fileId = await datasource.newFileId();
      final signedUploadResult = await bucket.signUpload(
        UploadUrlParams(
          objectPath: pathFormat.originalPathOf(workspaceId, fileId),
          contentType: normalizedParams.contentType,
          maxSizeBytes: normalizedParams.sizeBytes ?? 0,
        ),
      );

      if (signedUploadResult.isFailure) {
        return Result.failure(signedUploadResult.failure);
      }

      return Result.success(
        FileUploadEntity(fileId: fileId, upload: signedUploadResult.success),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<StoredFileEntity>> attach(
    String workspaceId,
    FileAttachmentParams params, {
    required String requestedByUserId,
  }) async {
    final normalizedFile = normalized(params.file);
    final isFileId = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    ).hasMatch(params.fileId);

    final isValidAttachment = isFileId && isValid(normalizedFile);

    if (isValidAttachment == false) {
      return Result.failure(InvalidFileParamsFailure(StackTrace.current));
    }

    try {
      if (await cannotHandle(workspaceId, params.owner, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final storedFile = await datasource.attach(
        workspaceId,
        FileAttachmentParams(
          fileId: params.fileId,
          file: normalizedFile,
          owner: params.owner,
          ownerId: params.ownerId,
        ),
        objectPath: pathFormat.originalPathOf(workspaceId, params.fileId),
        uploadedByUserId: requestedByUserId,
      );

      if (storedFile == null) {
        return Result.failure(FileNotFoundFailure(StackTrace.current));
      }

      return await withDownloadUrl(storedFile);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<StoredFileEntity>>> findByOwner(
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId, {
    required String requestedByUserId,
  }) async {
    try {
      final role = await memberDatasource.findRole(
        workspaceId,
        requestedByUserId,
      );

      if (role == null) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final storedFiles = await datasource.findByOwner(
        workspaceId,
        owner,
        ownerId,
      );

      if (storedFiles == null) {
        return Result.failure(FileNotFoundFailure(StackTrace.current));
      }

      final filesWithUrls = <StoredFileEntity>[];

      for (final storedFile in storedFiles) {
        final withUrlResult = await withDownloadUrl(storedFile);

        if (withUrlResult.isFailure) {
          return Result.failure(withUrlResult.failure);
        }

        filesWithUrls.add(withUrlResult.success);
      }

      return Result.success(filesWithUrls);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> delete(
    String workspaceId,
    String fileId, {
    required String requestedByUserId,
  }) async {
    try {
      final owner = await datasource.ownerOf(workspaceId, fileId);

      if (owner == null) {
        return Result.failure(FileNotFoundFailure(StackTrace.current));
      }

      if (await cannotHandle(workspaceId, owner, requestedByUserId)) {
        return Result.failure(WorkspaceAccessDeniedFailure(StackTrace.current));
      }

      final objectPaths = await datasource.delete(workspaceId, fileId);

      for (final objectPath in objectPaths) {
        final deletionResult = await bucket.delete(objectPath);

        if (deletionResult.isFailure) {
          return Result.failure(deletionResult.failure);
        }
      }

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  Future<Result<StoredFileEntity>> withDownloadUrl(
    StoredFileEntity storedFile,
  ) async {
    final signedDownloadResult = await bucket.signDownload(
      DownloadUrlParams(
        objectPath: storedFile.objectPath,
        contentType: storedFile.contentType,
      ),
    );

    if (signedDownloadResult.isFailure) {
      return Result.failure(signedDownloadResult.failure);
    }

    return Result.success(
      StoredFileEntity(
        id: storedFile.id,
        name: storedFile.name,
        contentType: storedFile.contentType,
        sizeBytes: storedFile.sizeBytes,
        uploadedByEmail: storedFile.uploadedByEmail,
        createdAt: storedFile.createdAt,
        objectPath: storedFile.objectPath,
        downloadUrl: signedDownloadResult.success.url.toString(),
      ),
    );
  }
}
