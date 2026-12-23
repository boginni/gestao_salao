import 'dart:io';

import '../../domain/failures/object_not_found_failure.dart';
import '../../domain/failures/object_too_large_failure.dart';

/// One file per object under [rootDirectory]. A body is written to a
/// temporary file first and renamed only once complete, so a reader never
/// sees half an upload.
class DiskObjectDatasource {
  const DiskObjectDatasource({required this.rootDirectory});

  final String rootDirectory;

  File fileOf(String objectPath) => File('$rootDirectory/$objectPath');

  Future<void> write(
    String objectPath,
    Stream<List<int>> bytes,
    int maxSizeBytes,
  ) async {
    final file = fileOf(objectPath);
    final temporaryFile = File(
      '${file.path}.upload-${DateTime.now().microsecondsSinceEpoch}',
    );

    await file.parent.create(recursive: true);

    final sink = temporaryFile.openWrite();
    var writtenBytes = 0;

    try {
      await for (final chunk in bytes) {
        writtenBytes += chunk.length;

        if (writtenBytes > maxSizeBytes) {
          throw ObjectTooLargeFailure(StackTrace.current);
        }

        sink.add(chunk);
      }

      await sink.close();
      await temporaryFile.rename(file.path);
    } catch (_) {
      await sink.close();

      if (temporaryFile.existsSync()) {
        await temporaryFile.delete();
      }

      rethrow;
    }
  }

  Future<Stream<List<int>>> read(String objectPath) async {
    final file = fileOf(objectPath);

    if (file.existsSync() == false) {
      throw ObjectNotFoundFailure(StackTrace.current);
    }

    return file.openRead();
  }

  Future<void> delete(String objectPath) async {
    final file = fileOf(objectPath);

    if (file.existsSync()) {
      await file.delete();
    }
  }
}
