import '../../../domain/dto/entities/file_owner_enum.dart';
import '../../../domain/dto/entities/stored_file_entity.dart';
import '../../../domain/failures/file_owner_not_found_failure.dart';
import '../../../domain/failures/invalid_file_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/repositories/file_picker_repository.dart';
import '../../../domain/repositories/file_repository.dart';
import 'attached_files_store.dart';

class AttachedFilesController {
  const AttachedFilesController(
    this.fileRepository,
    this.filePickerRepository, {
    required this.store,
    required this.workspaceId,
    required this.owner,
    required this.ownerId,
  });

  final FileRepository fileRepository;

  final FilePickerRepository filePickerRepository;

  final AttachedFilesStore store;

  final String workspaceId;

  final FileOwnerEnum owner;

  final String ownerId;

  /// Loads again on every visit, keeping what is shown meanwhile: download
  /// URLs expire, so a kept list would stop opening.
  Future<void> init() async {
    final isNothingShown = store.state is! AttachedFilesStoreSuccessState;

    if (isNothingShown) {
      store.state = AttachedFilesStoreState.loading();
    }

    store.changeFailure = null;

    final result = await fileRepository.findByOwner(
      workspaceId,
      owner,
      ownerId,
    );

    if (result.isFailure) {
      store.state = AttachedFilesStoreState.failure(result.failure);

      final isExpected =
          result.failure is WorkspaceAccessDeniedFailure ||
          result.failure is FileOwnerNotFoundFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    store.state = AttachedFilesStoreState.success(result.success);
  }

  Future<void> addFile() async {
    final pickResult = await filePickerRepository.pickOne();

    if (pickResult.isFailure) {
      store.changeFailure = pickResult.failure;
      pickResult.failure.throwError();
    }

    final pickedFile = pickResult.success;

    if (pickedFile == null) {
      return;
    }

    store.isChanging = true;
    store.changeFailure = null;

    final result = await fileRepository.upload(
      workspaceId,
      owner,
      ownerId,
      pickedFile,
    );

    store.isChanging = false;

    if (result.isFailure) {
      store.changeFailure = result.failure;

      final isExpected =
          result.failure is InvalidFileFailure ||
          result.failure is WorkspaceAccessDeniedFailure;

      if (isExpected) {
        return;
      }

      result.failure.throwError();
    }

    await init();
  }

  Future<void> delete(StoredFileEntity storedFile) async {
    store.isChanging = true;
    store.changeFailure = null;

    final result = await fileRepository.delete(workspaceId, storedFile.id);

    store.isChanging = false;

    if (result.isFailure) {
      store.changeFailure = result.failure;

      if (result.failure is WorkspaceAccessDeniedFailure) {
        return;
      }

      result.failure.throwError();
    }

    await init();
  }
}
