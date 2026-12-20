import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// Asks before deleting; pops `true` to delete.
class DeleteWorkspaceDialog extends StatelessWidget {
  const DeleteWorkspaceDialog({
    super.key,
    required this.workspaceName,
  });

  final String workspaceName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.delete_x(workspaceName)),
      content: Text(l10n.this_deletes_the_workspace_and_everyone_s_access),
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
