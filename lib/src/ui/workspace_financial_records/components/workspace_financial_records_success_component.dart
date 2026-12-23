import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/financial_summary_entity.dart';
import '../../../domain/logic/money_format.dart';
import '../../workspace_shell/components/workspace_module_scroll_component.dart';
import 'financial_records_sheet_widget.dart';

class WorkspaceFinancialRecordsSuccessComponent extends StatelessWidget {
  const WorkspaceFinancialRecordsSuccessComponent({
    super.key,
    required this.summary,
    required this.isSaving,
    required this.onAddRecord,
    required this.onOpenRecord,
    this.moneyFormat = const MoneyFormat(),
    this.sheetPageMaxWidth = 1200,
  });

  final FinancialSummaryEntity summary;

  final bool isSaving;

  final VoidCallback onAddRecord;

  final ValueChanged<String> onOpenRecord;

  final MoneyFormat moneyFormat;

  /// A sheet needs more room than reading text does.
  final double sheetPageMaxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final hasRecords = summary.records.isNotEmpty;

    return WorkspaceModuleScrollComponent(
      maxWidth: sheetPageMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.money_in_and_out, style: textTheme.titleLarge),
              ),
              FilledButton.icon(
                onPressed: isSaving ? null : onAddRecord,
                icon: const Icon(Icons.add),
                label: Text(l10n.new_record),
              ),
            ],
          ),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              Text(
                l10n.came_in_x(moneyFormat.toDisplay(summary.incomingCents)),
                style: textTheme.titleMedium,
              ),
              Text(
                l10n.went_out_x(moneyFormat.toDisplay(summary.outgoingCents)),
                style: textTheme.titleMedium,
              ),
              Text(
                l10n.balance_x(moneyFormat.toDisplay(summary.balanceCents)),
                style: textTheme.titleMedium,
              ),
            ],
          ),
          if (hasRecords)
            FinancialRecordsSheetWidget(
              records: summary.records,
              onOpenRecord: onOpenRecord,
            )
          else
            Text(l10n.no_money_recorded_yet),
        ],
      ),
    );
  }
}
