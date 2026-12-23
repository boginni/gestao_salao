import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/financial_record_direction_enum.dart';
import '../../../domain/dto/entities/financial_record_entity.dart';
import '../../../domain/logic/money_format.dart';

/// A tap on a record opens its details.
class FinancialRecordsSheetWidget extends StatelessWidget {
  const FinancialRecordsSheetWidget({
    super.key,
    required this.records,
    required this.onOpenRecord,
    this.moneyFormat = const MoneyFormat(),
  });

  final List<FinancialRecordEntity> records;

  final ValueChanged<String> onOpenRecord;

  final MoneyFormat moneyFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizations = MaterialLocalizations.of(context);

    return AppSheetWidget(
      columns: [
        AppSheetColumnRecord(
          label: l10n.date,
          minWidth: 120,
          hidingPriority: 1,
        ),
        AppSheetColumnRecord(label: l10n.movement, minWidth: 96),
        AppSheetColumnRecord(label: l10n.description, minWidth: 200, flex: 3),
        AppSheetColumnRecord(
          label: l10n.amount,
          minWidth: 120,
          isNumeric: true,
        ),
        AppSheetColumnRecord(
          label: l10n.invoice,
          minWidth: 100,
          flex: 0,
          hidingPriority: 2,
        ),
        AppSheetColumnRecord(
          label: l10n.by,
          minWidth: 180,
          flex: 2,
          hidingPriority: 3,
        ),
      ],
      rows: [
        for (final record in records)
          AppSheetRowRecord(
            onTap: () => onOpenRecord(record.id),
            cells: [
              Text(localizations.formatShortDate(record.occurredAt.toLocal())),
              Text(
                record.direction == FinancialRecordDirectionEnum.incoming
                    ? l10n.money_came_in
                    : l10n.money_went_out,
              ),
              Text(record.description),
              Text(moneyFormat.toDisplay(record.amountCents)),
              Text(record.invoiceNumber),
              Text(record.createdByEmail),
            ],
          ),
      ],
    );
  }
}
