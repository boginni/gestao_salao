import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/stored_file_entity.dart';

/// A square with the image, or an icon for other files, its name below and
/// a delete button in the corner.
class AttachedFileTileWidget extends StatelessWidget {
  const AttachedFileTileWidget({
    super.key,
    required this.storedFile,
    required this.isEnabled,
    required this.onOpen,
    required this.onDelete,
    this.size = 120,
  });

  final StoredFileEntity storedFile;

  final bool isEnabled;

  /// Null when the file can't be opened in the app yet.
  final VoidCallback? onOpen;

  final VoidCallback onDelete;

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fileIcon = Icon(
      Icons.insert_drive_file_outlined,
      size: 40,
      color: colorScheme.onSurfaceVariant,
    );

    return SizedBox(
      width: size,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Stack(
            children: [
              Material(
                color: colorScheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: colorScheme.outline),
                  borderRadius: BorderRadius.circular(8),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onOpen,
                  child: SizedBox.square(
                    dimension: size,
                    child: storedFile.isImage
                        ? Image.network(
                            storedFile.downloadUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return fileIcon;
                            },
                          )
                        : fileIcon,
                  ),
                ),
              ),
              PositionedDirectional(
                top: 4,
                end: 4,
                child: IconButton.filledTonal(
                  tooltip: context.l10n.delete,
                  visualDensity: VisualDensity.compact,
                  onPressed: isEnabled ? onDelete : null,
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
            ],
          ),
          Text(
            storedFile.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
