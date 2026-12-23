import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/workspace_entity.dart';
import '../../../domain/failures/workspace_access_denied_failure.dart';
import '../../../domain/failures/workspace_has_invoices_failure.dart';

class WorkspaceDetailsSuccessComponent extends StatelessWidget {
  const WorkspaceDetailsSuccessComponent({
    super.key,
    required this.workspace,
    required this.isDeleting,
    required this.deletionFailure,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkspaceEntity workspace;

  final bool isDeleting;

  final Failure? deletionFailure;

  final VoidCallback onEdit;

  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasAddress = workspace.address.isNotEmpty;
    final deletionFailure = this.deletionFailure;
    final deletionFailureText = switch (deletionFailure) {
      WorkspaceAccessDeniedFailure() =>
        l10n.only_the_owner_can_delete_the_workspace,
      WorkspaceHasInvoicesFailure() =>
        l10n.a_workspace_that_issued_invoices_cannot_be_deleted,
      _ => l10n.could_not_delete_the_workspace,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(l10n.workspace, style: theme.textTheme.titleLarge),
        Card.outlined(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: Text(workspace.name),
                subtitle: hasAddress ? Text(workspace.address) : null,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    OutlinedButton.icon(
                      onPressed: isDeleting ? null : onDelete,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.delete_workspace),
                    ),
                    FilledButton.icon(
                      onPressed: isDeleting ? null : onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(l10n.edit),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (deletionFailure != null)
          Text(
            deletionFailureText,
            style: TextStyle(color: theme.colorScheme.error),
          ),
      ],
    );
  }
}
