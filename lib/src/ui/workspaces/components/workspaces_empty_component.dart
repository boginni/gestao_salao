import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class WorkspacesEmptyComponent extends StatelessWidget {
  const WorkspacesEmptyComponent({
    super.key,
    required this.onCreateWorkspace,
  });

  final VoidCallback onCreateWorkspace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              l10n.you_have_no_workspaces_yet,
              textAlign: TextAlign.center,
            ),
            FilledButton.icon(
              onPressed: onCreateWorkspace,
              icon: const Icon(Icons.add),
              label: Text(l10n.create_workspace),
            ),
          ],
        ),
      ),
    );
  }
}
