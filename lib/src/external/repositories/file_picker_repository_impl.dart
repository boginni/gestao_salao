import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/picked_file_entity.dart';
import '../../domain/repositories/file_picker_repository.dart';
import '../datasources/file_picker_datasource.dart';

class FilePickerRepositoryImpl implements FilePickerRepository {
  const FilePickerRepositoryImpl(this.datasource);

  final FilePickerDatasource datasource;

  @override
  Future<Result<PickedFileEntity?>> pickOne() async {
    try {
      return Result.success(await datasource.pickOne());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
