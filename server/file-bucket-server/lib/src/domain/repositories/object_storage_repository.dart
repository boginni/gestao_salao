import 'package:error_handler_with_result/error_handler_with_result.dart';

/// Paths reach here already checked by `ObjectPathFormat`.
abstract interface class ObjectStorageRepository {
  /// Fails with `ObjectTooLargeFailure` past [maxSizeBytes], keeping nothing
  /// of the body. A second write to the same path replaces the first.
  Future<Result<void>> write(
    String objectPath,
    Stream<List<int>> bytes,
    int maxSizeBytes,
  );

  /// Fails with `ObjectNotFoundFailure` when nothing was written there.
  Future<Result<Stream<List<int>>>> read(String objectPath);

  /// Succeeds also when nothing was there.
  Future<Result<void>> delete(String objectPath);
}
