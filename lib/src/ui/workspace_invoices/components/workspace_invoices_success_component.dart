import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/invoice_summary_entity.dart';
import '../../workspace_shell/components/workspace_module_scroll_component.dart';
import 'invoices_sheet_widget.dart';

class WorkspaceInvoicesSuccessComponent extends StatelessWidget {
  const WorkspaceInvoicesSuccessComponent({
    super.key,
    required this.invoices,
    required this.onIssue,
    required this.onOpen,
    this.sheetPageMaxWidth = 1200,
  });

  final List<InvoiceSummaryEntity> invoices;

  final VoidCallback onIssue;

  final ValueChanged<InvoiceSummaryEntity> onOpen;

  /// A sheet needs more room than reading text does.
  final double sheetPageMaxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return WorkspaceModuleScrollComponent(
      maxWidth: sheetPageMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.invoices, style: theme.textTheme.titleLarge),
              ),
              FilledButton.icon(
                onPressed: onIssue,
                icon: const Icon(Icons.add),
                label: Text(l10n.issue_invoice),
              ),
            ],
          ),
          InvoicesSheetWidget(
            invoices: invoices,
            onOpen: onOpen,
          ),
        ],
      ),
    );
  }
}
