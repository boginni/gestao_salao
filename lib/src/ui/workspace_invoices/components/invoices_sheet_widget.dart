import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/invoice_summary_entity.dart';
import '../../../domain/logic/money_format.dart';
import 'invoice_status_chip_widget.dart';

class InvoicesSheetWidget extends StatelessWidget {
  const InvoicesSheetWidget({
    super.key,
    required this.invoices,
    required this.onOpen,
    this.moneyFormat = const MoneyFormat(),
  });

  final List<InvoiceSummaryEntity> invoices;

  final ValueChanged<InvoiceSummaryEntity> onOpen;

  final MoneyFormat moneyFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);

    return AppSheetWidget(
      columns: [
        AppSheetColumnRecord(
          label: l10n.number,
          minWidth: 96,
          flex: 0,
          isNumeric: true,
        ),
        AppSheetColumnRecord(
          label: l10n.series,
          minWidth: 80,
          flex: 0,
          isNumeric: true,
          hidingPriority: 2,
        ),
        AppSheetColumnRecord(label: l10n.client, minWidth: 200, flex: 3),
        AppSheetColumnRecord(
          label: l10n.amount,
          minWidth: 140,
          isNumeric: true,
        ),
        AppSheetColumnRecord(
          label: l10n.date,
          minWidth: 120,
          hidingPriority: 1,
        ),
        AppSheetColumnRecord(label: l10n.status, minWidth: 160, flex: 0),
      ],
      rows: [
        for (final invoice in invoices)
          AppSheetRowRecord(
            onTap: () => onOpen(invoice),
            cells: [
              Text('${invoice.number}'),
              Text(invoice.series),
              Text(invoice.takerName),
              Text(moneyFormat.toDisplay(invoice.totalCents)),
              Text(localizations.formatShortDate(invoice.createdAt.toLocal())),
              InvoiceStatusChipWidget(status: invoice.status),
            ],
          ),
      ],
    );
  }
}
