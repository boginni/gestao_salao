import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class WorkspaceClientsEmptyComponent extends StatelessWidget {
  const WorkspaceClientsEmptyComponent({
    super.key,
    required this.onRegister,
  });

  final VoidCallback onRegister;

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
            Text(l10n.no_client_registered_yet, textAlign: TextAlign.center),
            FilledButton.icon(
              onPressed: onRegister,
              icon: const Icon(Icons.person_add_alt_outlined),
              label: Text(l10n.register_client),
            ),
          ],
        ),
      ),
    );
  }
}
