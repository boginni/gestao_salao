import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/file_owner_enum.dart';
import '../../domain/dto/entities/picked_file_entity.dart';
import '../../domain/dto/entities/stored_file_entity.dart';
import '../../domain/repositories/file_repository.dart';
import '../datasources/bucket_upload_datasource.dart';
import '../datasources/file_datasource.dart';

class FileRepositoryImpl implements FileRepository {
  const FileRepositoryImpl(this.datasource, this.bucketUploadDatasource);

  final FileDatasource datasource;

  final BucketUploadDatasource bucketUploadDatasource;

  @override
  Future<Result<List<StoredFileEntity>>> findByOwner(
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId,
  ) async {
    try {
      return Result.success(
        await datasource.findByOwner(workspaceId, owner, ownerId),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<StoredFileEntity>> upload(
    String workspaceId,
    FileOwnerEnum owner,
    String ownerId,
    PickedFileEntity pickedFile,
  ) async {
    try {
      final fileUpload = await datasource.prepareUpload(
        workspaceId,
        pickedFile,
      );

      await bucketUploadDatasource.send(fileUpload, pickedFile.bytes);

      return Result.success(
        await datasource.attach(
          workspaceId,
          owner,
          ownerId,
          fileId: fileUpload.fileId,
          pickedFile: pickedFile,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> delete(String workspaceId, String fileId) async {
    try {
      return Result.success(await datasource.delete(workspaceId, fileId));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
