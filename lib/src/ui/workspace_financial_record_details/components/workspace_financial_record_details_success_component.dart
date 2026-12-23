import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/financial_record_direction_enum.dart';
import '../../../domain/dto/entities/financial_record_entity.dart';
import '../../../domain/logic/money_format.dart';
import 'financial_record_field_widget.dart';

/// The record's fields, and a way to its invoice
/// when an issued invoice created it.
class WorkspaceFinancialRecordDetailsSuccessComponent extends StatelessWidget {
  const WorkspaceFinancialRecordDetailsSuccessComponent({
    super.key,
    required this.record,
    required this.onOpenInvoice,
    this.moneyFormat = const MoneyFormat(),
    this.maxWidth = 640,
  });

  final FinancialRecordEntity record;

  final VoidCallback onOpenInvoice;

  final MoneyFormat moneyFormat;

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);
    final occurredAt = record.occurredAt.toLocal();
    final occurredTime = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(occurredAt),
    );
    final isIncoming =
        record.direction == FinancialRecordDirectionEnum.incoming;
    final hasInvoice = record.invoiceId.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              FinancialRecordFieldWidget(
                label: l10n.movement,
                value: isIncoming ? l10n.money_came_in : l10n.money_went_out,
              ),
              FinancialRecordFieldWidget(
                label: l10n.amount,
                value: moneyFormat.toDisplay(record.amountCents),
              ),
              FinancialRecordFieldWidget(
                label: l10n.description,
                value: record.description,
              ),
              FinancialRecordFieldWidget(
                label: l10n.date,
                value:
                    '${localizations.formatFullDate(occurredAt)}, $occurredTime',
              ),
              FinancialRecordFieldWidget(
                label: l10n.by,
                value: record.createdByEmail,
              ),
              if (hasInvoice)
                FinancialRecordFieldWidget(
                  label: l10n.invoice,
                  value: record.invoiceNumber,
                ),
              if (hasInvoice)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    onPressed: onOpenInvoice,
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: Text(l10n.open_invoice),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
