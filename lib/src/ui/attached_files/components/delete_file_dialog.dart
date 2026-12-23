import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// Asks before deleting; pops `true` to delete.
class DeleteFileDialog extends StatelessWidget {
  const DeleteFileDialog({super.key, required this.fileName});

  final String fileName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.delete_x(fileName)),
      content: Text(l10n.this_cannot_be_undone),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    );
  }
}
