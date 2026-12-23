import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/stored_file_entity.dart';

/// The image at full size, loaded straight from the bucket.
class ImagePreviewDialog extends StatelessWidget {
  const ImagePreviewDialog({super.key, required this.storedFile});

  final StoredFileEntity storedFile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Dialog(
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(storedFile.name),
            trailing: IconButton(
              tooltip: l10n.close,
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          Flexible(
            child: InteractiveViewer(
              child: Image.network(
                storedFile.downloadUrl,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l10n.could_not_load_this_image),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
