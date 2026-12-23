import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/financial_record_direction_enum.dart';
import '../../../domain/logic/money_format.dart';
import '../controllers/workspace_financial_records_store.dart';

/// Money in or out with no invoice; pops `true` once its form is valid.
class NewFinancialRecordDialog extends StatelessWidget {
  const NewFinancialRecordDialog({
    super.key,
    required this.store,
    this.moneyFormat = const MoneyFormat(),
  });

  final WorkspaceFinancialRecordsStore store;

  final MoneyFormat moneyFormat;

  String? validateAmount(String? typedAmount, AppLocalizations l10n) {
    final amountCents = moneyFormat.parseCents(typedAmount ?? '');
    final isAmountAboveZero = amountCents != null && amountCents > 0;

    return isAmountAboveZero ? null : l10n.type_an_amount_above_0;
  }

  String? validateDescription(String? description, AppLocalizations l10n) {
    final hasDescription = description?.trim().isNotEmpty ?? false;

    return hasDescription ? null : l10n.type_a_description;
  }

  void confirm(BuildContext context) {
    final isFormValid = store.formKey.currentState?.validate() ?? false;

    if (isFormValid) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return AlertDialog(
          title: Text(l10n.new_record),
          content: Form(
            key: store.formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                SegmentedButton<FinancialRecordDirectionEnum>(
                  segments: [
                    ButtonSegment(
                      value: FinancialRecordDirectionEnum.incoming,
                      icon: const Icon(Icons.south_west),
                      label: Text(l10n.money_came_in),
                    ),
                    ButtonSegment(
                      value: FinancialRecordDirectionEnum.outgoing,
                      icon: const Icon(Icons.north_east),
                      label: Text(l10n.money_went_out),
                    ),
                  ],
                  selected: {store.direction},
                  onSelectionChanged: (directions) =>
                      store.direction = directions.first,
                ),
                TextFormField(
                  controller: store.amountController,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.amount,
                    prefixText: r'R$ ',
                  ),
                  validator: (amount) => validateAmount(amount, l10n),
                ),
                TextFormField(
                  controller: store.descriptionController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.description,
                    helperText: l10n.such_as_rent_or_a_cash_sale,
                  ),
                  validator: (description) =>
                      validateDescription(description, l10n),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => confirm(context),
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }
}
