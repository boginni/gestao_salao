import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/stored_file_entity.dart';
import '../../../domain/failures/file_owner_not_found_failure.dart';
import '../../../domain/failures/invalid_file_failure.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../controllers/attached_files_store.dart';
import 'attached_file_tile_widget.dart';
import 'delete_file_dialog.dart';
import 'image_preview_dialog.dart';

/// A page's "Files" section, without its own scroll.
class AttachedFilesSectionComponent extends StatelessWidget {
  const AttachedFilesSectionComponent({
    super.key,
    required this.store,
    required this.onAdd,
    required this.onDelete,
    required this.onTryAgain,
  });

  final AttachedFilesStore store;

  final VoidCallback onAdd;

  final ValueChanged<StoredFileEntity> onDelete;

  final VoidCallback onTryAgain;

  String failureText(Failure failure, AppLocalizations l10n) {
    return switch (failure) {
      InvalidFileFailure() => l10n.this_file_cannot_be_sent,
      WorkspaceAccessDeniedFailure() =>
        l10n.only_owners_and_administrators_can_change_these_files,
      FileOwnerNotFoundFailure() => l10n.this_record_was_not_found,
      _ => l10n.something_went_wrong_with_the_files,
    };
  }

  Future<void> confirmDeletion(
    BuildContext context,
    StoredFileEntity storedFile,
  ) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return DeleteFileDialog(fileName: storedFile.name);
      },
    );

    if (isConfirmed ?? false) {
      onDelete(storedFile);
    }
  }

  void openPreview(BuildContext context, StoredFileEntity storedFile) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return ImagePreviewDialog(storedFile: storedFile);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final changeFailure = store.changeFailure;
        final isEnabled = store.isChanging == false;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(l10n.files, style: theme.textTheme.titleMedium),
                ),
                if (store.isChanging)
                  const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                OutlinedButton.icon(
                  onPressed: isEnabled ? onAdd : null,
                  icon: const Icon(Icons.upload_file_outlined),
                  label: Text(l10n.add_file),
                ),
              ],
            ),
            if (changeFailure != null)
              Text(
                failureText(changeFailure, l10n),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            switch (store.state) {
              AttachedFilesStoreInitialState() => const SizedBox.shrink(),
              AttachedFilesStoreLoadingState() => const Center(
                child: CircularProgressIndicator(),
              ),
              AttachedFilesStoreSuccessState(:final files) when files.isEmpty =>
                Text(
                  l10n.no_files_yet,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              AttachedFilesStoreSuccessState(:final files) => Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final storedFile in files)
                    AttachedFileTileWidget(
                      storedFile: storedFile,
                      isEnabled: isEnabled,
                      onOpen: storedFile.isImage
                          ? () => openPreview(context, storedFile)
                          : null,
                      onDelete: () => confirmDeletion(context, storedFile),
                    ),
                ],
              ),
              AttachedFilesStoreFailureState(:final failure) => Row(
                spacing: 8,
                children: [
                  Expanded(child: Text(failureText(failure, l10n))),
                  TextButton(
                    onPressed: onTryAgain,
                    child: Text(l10n.try_again),
                  ),
                ],
              ),
            },
          ],
        );
      },
    );
  }
}
