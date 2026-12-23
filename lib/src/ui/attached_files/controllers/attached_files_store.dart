import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/stored_file_entity.dart';

/// The files section of a page that owns files: a product, a client, a
/// session. Kept per owner, like its page's store.
class AttachedFilesStore extends ChangeNotifier
    implements ValueListenable<AttachedFilesStoreState> {
  AttachedFilesStoreState _state = AttachedFilesStoreState.initial();

  AttachedFilesStoreState get state => _state;

  set state(AttachedFilesStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  AttachedFilesStoreState get value => _state;

  bool _isChanging = false;

  /// Uploading or deleting.
  bool get isChanging => _isChanging;

  set isChanging(bool value) {
    _isChanging = value;
    notifyListeners();
  }

  Failure? _changeFailure;

  /// Why the last upload or deletion failed, shown above the files.
  Failure? get changeFailure => _changeFailure;

  set changeFailure(Failure? value) {
    _changeFailure = value;
    notifyListeners();
  }
}

sealed class AttachedFilesStoreState {
  const AttachedFilesStoreState();

  factory AttachedFilesStoreState.initial() = AttachedFilesStoreInitialState;

  factory AttachedFilesStoreState.loading() = AttachedFilesStoreLoadingState;

  factory AttachedFilesStoreState.success(List<StoredFileEntity> files) =
      AttachedFilesStoreSuccessState;

  factory AttachedFilesStoreState.failure(Failure failure) =
      AttachedFilesStoreFailureState;
}

class AttachedFilesStoreInitialState extends AttachedFilesStoreState {
  const AttachedFilesStoreInitialState();
}

class AttachedFilesStoreLoadingState extends AttachedFilesStoreState {
  const AttachedFilesStoreLoadingState();
}

class AttachedFilesStoreSuccessState extends AttachedFilesStoreState {
  const AttachedFilesStoreSuccessState(this.files);

  final List<StoredFileEntity> files;
}

class AttachedFilesStoreFailureState extends AttachedFilesStoreState {
  const AttachedFilesStoreFailureState(this.failure);

  final Failure failure;
}
