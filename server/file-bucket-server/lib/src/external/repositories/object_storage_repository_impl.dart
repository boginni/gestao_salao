import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/repositories/object_storage_repository.dart';
import '../datasources/disk_object_datasource.dart';

class ObjectStorageRepositoryImpl implements ObjectStorageRepository {
  const ObjectStorageRepositoryImpl(this.datasource);

  final DiskObjectDatasource datasource;

  @override
  Future<Result<void>> write(
    String objectPath,
    Stream<List<int>> bytes,
    int maxSizeBytes,
  ) async {
    try {
      return Result.success(
        await datasource.write(objectPath, bytes, maxSizeBytes),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<Stream<List<int>>>> read(String objectPath) async {
    try {
      return Result.success(await datasource.read(objectPath));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> delete(String objectPath) async {
    try {
      return Result.success(await datasource.delete(objectPath));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
