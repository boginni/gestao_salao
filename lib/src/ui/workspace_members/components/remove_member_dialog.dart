import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

/// Asks before removing; pops `true` to remove.
class RemoveMemberDialog extends StatelessWidget {
  const RemoveMemberDialog({
    super.key,
    required this.memberEmail,
  });

  final String memberEmail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(l10n.remove_x(memberEmail)),
      content: Text(l10n.x_will_lose_access_to_this_workspace(memberEmail)),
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
          child: Text(l10n.remove),
        ),
      ],
    );
  }
}
