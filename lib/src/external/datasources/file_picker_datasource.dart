import 'package:file_picker/file_picker.dart';
import 'package:mime/mime.dart';

import '../../domain/dto/entities/picked_file_entity.dart';

class FilePickerDatasource {
  const FilePickerDatasource();

  /// Null when the user closed the picker without choosing.
  Future<PickedFileEntity?> pickOne() async {
    final platformFiles = await FilePicker.pickFiles();

    if (platformFiles.isEmpty) {
      return null;
    }

    final platformFile = platformFiles.first;

    return PickedFileEntity(
      name: platformFile.name,
      contentType:
          lookupMimeType(platformFile.name) ?? 'application/octet-stream',
      bytes: await platformFile.readAsBytes(),
    );
  }
}
