import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/picked_file_entity.dart';

abstract interface class FilePickerRepository {
  /// Null when the user closed the picker without choosing.
  Future<Result<PickedFileEntity?>> pickOne();
}
