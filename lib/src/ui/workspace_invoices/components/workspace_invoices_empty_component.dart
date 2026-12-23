import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class WorkspaceInvoicesEmptyComponent extends StatelessWidget {
  const WorkspaceInvoicesEmptyComponent({
    super.key,
    required this.onIssue,
  });

  final VoidCallback onIssue;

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
            Text(l10n.no_invoice_issued_yet, textAlign: TextAlign.center),
            FilledButton.icon(
              onPressed: onIssue,
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(l10n.issue_invoice),
            ),
          ],
        ),
      ),
    );
  }
}
